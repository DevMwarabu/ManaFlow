import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';

import '../models/meal_entry.dart';
import '../Constants.dart';

/// Offline-first repository for ManaFlow.
/// - Caches 30-day program in Hive box `days_program`
/// - Persists meal history in `meal_history` (already used elsewhere)
/// - Falls back to cache when offline or API fails
class SyncRepository {
  SyncRepository(this._mealBox, this._daysBox);

  static SyncRepository? _instance;
  static SyncRepository get I => _instance!;
  static void init(Box<MealEntry> mealBox, Box daysBox) {
    _instance = SyncRepository(mealBox, daysBox);
  }

  /// Creates or updates a meal for a specific date and type. Sends to backend and updates local cache.
  Future<bool> upsertMeal({
    required DateTime date,
    required String type,
    required String title,
    required bool isDetox,
    required List<String> ingredients,
    required String steps,
  }) async {
    // Build request
    try {
      final uri = Uri.parse('$kApiBase$kMealImportPathSingle');
      final dateKey = '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final body = jsonEncode({
        'date': dateKey,
        'type': type.toLowerCase(),
        'title': title,
        'is_detox': isDetox,
        'ingredients': ingredients,
        'steps': steps,
      });
      final resp = await http.post(
        uri,
        headers: _authHeaders(jsonBody: true),
        body: body,
      );
      final ok = resp.statusCode >= 200 && resp.statusCode < 300;
      if (kDebugMode) {
        debugPrint('[SyncRepository] import-one ${resp.statusCode} ${ok ? 'OK' : 'FAIL'}');
        if (!ok) debugPrint(resp.body);
      }
      if (ok) {
        // Update local history cache for that day/type
        final key = '${dateKey}_${type.toLowerCase()}';
        final entry = MealEntry(
          date: DateTime(date.year, date.month, date.day),
          title: title,
          type: type.toLowerCase(),
          isDetox: isDetox,
          ingredients: ingredients,
          steps: steps,
        );
        try {
          await _mealBox.put(key, entry);
        } catch (_) {}
        // Invalidate days_program cache minimalistically (optional)
        try { await _daysBox.delete('v2'); } catch (_) {}
      }
      return ok;
    } catch (_) {
      return false;
    }
  }

  /// Removes duplicate meal entries from the local Hive `meal_history` box.
  /// A duplicate is defined as same day (YYYY-MM-DD) and same type (breakfast/lunch/dinner).
  /// Keeps the entry with the latest computed datetime (based on type time windows).
  Future<void> pruneMealHistoryDuplicates() async {
    final allKeys = _mealBox.keys.toList(growable: false);

    // Step 1: Normalize any legacy keys that used full ISO datetime before the underscore
    // e.g., 2025-09-23T00:00:00.000Z_breakfast -> 2025-09-23_breakfast
    final keysToDelete = <dynamic>[];
    for (final k in allKeys) {
      if (k is String && k.contains('_')) {
        final parts = k.split('_');
        if (parts.isNotEmpty) {
          final datePart = parts.first;
          final typePart = parts.length > 1 ? parts.sublist(1).join('_') : '';
          // If datePart contains 'T', convert to date-only
          if (datePart.contains('T')) {
            final normalizedDate = datePart.split('T').first;
            final normalizedType = typePart.toLowerCase();
            final newKey = '${normalizedDate}_${normalizedType}';
            final val = _mealBox.get(k);
            if (val != null) {
              // Write to normalized key (overwrite if exists)
              await _mealBox.put(newKey, val);
              keysToDelete.add(k);
            }
          }
        }
      }
    }
    for (final k in keysToDelete) {
      try { await _mealBox.delete(k); } catch (_) {}
    }

    final byKey = <String, MealEntry>{};
    final extras = <dynamic>[]; // keys to delete
    for (final k in _mealBox.keys) {
      final e = _mealBox.get(k);
      if (e == null) continue;
      final dayOnly = DateTime(e.date.year, e.date.month, e.date.day);
      final dateKey = dayOnly.toIso8601String().split('T').first;
      final type = e.type.toLowerCase();
      final comp = '${dateKey}_${type}';
      final prev = byKey[comp];
      if (prev == null) {
        byKey[comp] = e;
      } else {
        final newer = _dateTimeWithType(e).isAfter(_dateTimeWithType(prev)) ? e : prev;
        final older = identical(newer, e) ? prev : e;
        // mark the key of the older for deletion, if known
        final olderKey = _mealBox.keys.firstWhere(
          (kk) => _mealBox.get(kk) == older,
          orElse: () => null,
        );
        if (olderKey != null) extras.add(olderKey);
        byKey[comp] = newer;
      }
    }
    for (final k in extras) {
      try { await _mealBox.delete(k); } catch (_) {}
    }
  }

  final Box<MealEntry> _mealBox;
  final Box _daysBox; // stores: {'fetched_at': epoch_ms, 'days': Map<int, List<Map>>}

  /// One-time migration flag key
  static const String _kMigrationDoneKey = 'migrated_meals_v1';
  static const String _kMigrationBoxName = 'migration_state';

  Map<String, String> _authHeaders({bool jsonBody = false}) {
    final headers = <String, String>{};
    if (jsonBody) headers['Content-Type'] = 'application/json';
    if (kApiToken.isNotEmpty) headers['Authorization'] = 'Bearer $kApiToken';
    return headers;
  }

  // Compute a representative DateTime for a meal entry based on its type (breakfast/lunch/dinner)
  DateTime _dateTimeWithType(MealEntry e) {
    final h = _hourForType(e.type);
    return DateTime(e.date.year, e.date.month, e.date.day, h, 0);
  }

  int _hourForType(String type) {
    switch (type.toLowerCase()) {
      case 'breakfast':
        return 8;
      case 'lunch':
        return 13;
      case 'dinner':
        return 19;
      default:
        return 12;
    }
  }

  /// Kicks off a one-time migration of locally cached meals to the backend (MySQL).
  /// - Posts all meals in `meal_history` to `$kApiBase` using a bulk endpoint.
  /// - Marks each item as migrated to avoid duplicates.
  /// - Sets a global migrated flag when everything succeeds.
  Future<void> runOneTimeMigrationIfNeeded() async {
    // Ensure migration box is available
    final migBox = Hive.box(_kMigrationBoxName);
    final already = migBox.get(_kMigrationDoneKey) == true;
    if (already) return;

    // Prepare items and deduplicate by composite key: YYYY-MM-DD_type
    final itemsMap = <String, MealEntry>{};
    for (final e in _mealBox.values) {
      final dayOnly = DateTime(e.date.year, e.date.month, e.date.day);
      final dateKey = dayOnly.toIso8601String().split('T').first;
      final composite = '${dateKey}_${e.type.toLowerCase()}';
      // Skip if item already migrated individually
      if (migBox.get('migrated:$composite') == true) continue;
      itemsMap[composite] = e;
    }
    if (itemsMap.isEmpty) {
      if (kDebugMode) {
        debugPrint('[SyncRepository] No local items to migrate. Marking as done.');
      }
      await migBox.put(_kMigrationDoneKey, true);
      return;
    }

    final payloadItems = itemsMap.entries.map((kv) {
      final e = kv.value;
      final dayOnly = DateTime(e.date.year, e.date.month, e.date.day);
      final dateKey = dayOnly.toIso8601String().split('T').first;
      return {
        'date': dateKey,
        'type': e.type,
        'title': e.title,
        'is_detox': e.isDetox,
        'ingredients': e.ingredients,
        'steps': e.steps,
      };
    }).toList(growable: false);

    final uri = Uri.parse('$kApiBase$kMealsImportPath');
    if (kDebugMode) {
      debugPrint('[SyncRepository] Migrating ${payloadItems.length} items to BULK $uri');
    }
    try {
      final resp = await http
          .post(
            uri,
            headers: _authHeaders(jsonBody: true),
            body: json.encode({'items': payloadItems}),
          )
          .timeout(const Duration(seconds: 15));
      if (kDebugMode) {
        debugPrint('[SyncRepository] Bulk import status: ${resp.statusCode} body: ${resp.body.substring(0, resp.body.length > 200 ? 200 : resp.body.length)}');
      }
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        // Mark each as migrated
        for (final key in itemsMap.keys) {
          await migBox.put('migrated:$key', true);
        }
        await migBox.put(_kMigrationDoneKey, true);
      } else {
        // If bulk fails, try best-effort per-item to maximize progress
        await _migratePerItem(itemsMap);
      }
    } catch (_) {
      if (kDebugMode) {
        debugPrint('[SyncRepository] Bulk import failed due to exception, trying per-item fallback');
      }
      // Network error: try per-item fallback
      await _migratePerItem(itemsMap);
    }
  }

  Future<void> _migratePerItem(Map<String, MealEntry> itemsMap) async {
    final migBox = Hive.box(_kMigrationBoxName);
    for (final entry in itemsMap.entries) {
      final key = entry.key;
      final e = entry.value;
      final dayOnly = DateTime(e.date.year, e.date.month, e.date.day);
      final dateKey = dayOnly.toIso8601String().split('T').first;
      final uri = Uri.parse('$kApiBase$kMealImportPathSingle');
      if (kDebugMode) {
        debugPrint('[SyncRepository] Import one $uri for $key');
      }
      try {
        final resp = await http
            .post(
              uri,
              headers: _authHeaders(jsonBody: true),
              body: json.encode({
                'date': dateKey,
                'type': e.type,
                'title': e.title,
                'is_detox': e.isDetox,
                'ingredients': e.ingredients,
                'steps': e.steps,
              }),
            )
            .timeout(const Duration(seconds: 10));
        if (resp.statusCode >= 200 && resp.statusCode < 300) {
          await migBox.put('migrated:$key', true);
        } else if (kDebugMode) {
          debugPrint('[SyncRepository] Import one failed for $key: ${resp.statusCode} ${resp.body}');
        }
      } catch (_) {
        // ignore and continue
      }
    }
    // Consider migration complete if all items migrated
    final remaining = itemsMap.keys.where((k) => migBox.get('migrated:$k') != true).isNotEmpty;
    if (!remaining) {
      await migBox.put(_kMigrationDoneKey, true);
      if (kDebugMode) {
        debugPrint('[SyncRepository] Migration complete.');
      }
    }
  }

  /// Returns the 30-day program as a map of day_number -> list of meals.
  /// Cache-first; if cache looks incomplete (<3 meals in any day) or forceRefresh, try network and update cache.
  Future<Map<int, List<Map<String, dynamic>>>> getDaysProgram({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = _readCachedDays();
      if (cached != null) {
        final looksIncomplete = _daysCacheLooksIncomplete(cached);
        if (!looksIncomplete) return cached;
        if (kDebugMode) debugPrint('[SyncRepository] Cached /days looks incomplete; attempting remote refresh');
      }
    }

    Map<int, List<Map<String, dynamic>>>? remote;
    try {
      final uri = Uri.parse('$kApiBase/days');
      if (kDebugMode) debugPrint('[SyncRepository] GET $uri');
      final resp = await http.get(uri, headers: _authHeaders()).timeout(const Duration(seconds: 10));
      if (kDebugMode) debugPrint('[SyncRepository] /days status: ${resp.statusCode}');
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final list = json.decode(resp.body) as List;
        final map = <int, List<Map<String, dynamic>>>{};
        for (final d in list) {
          final dd = (d as Map).cast<String, dynamic>();
          final dn = (dd['day_number'] as num).toInt();
          final meals = ((dd['meals'] as List?) ?? [])
              .map((e) => (e as Map).cast<String, dynamic>())
              .toList(growable: false);
          map[dn] = meals;
        }
        await _daysBox.put('v2', {
          'fetched_at': DateTime.now().millisecondsSinceEpoch,
          'days': map,
        });
        remote = map;
      }
    } catch (_) {
      // ignore; will use cache below
    }

    return remote ?? _readCachedDays() ?? <int, List<Map<String, dynamic>>>{};
  }

  bool _daysCacheLooksIncomplete(Map<int, List<Map<String, dynamic>>> days) {
    // Consider complete if all present days have at least 3 meals
    for (final entry in days.entries) {
      final meals = entry.value;
      if (meals.length < 3) return true;
    }
    return false;
  }

  Map<int, List<Map<String, dynamic>>>? _readCachedDays() {
    final cached = _daysBox.get('v2');
    if (cached is Map) {
      final days = cached['days'];
      if (days is Map) {
        final result = <int, List<Map<String, dynamic>>>{};
        days.forEach((k, v) {
          final key = k is int ? k : int.tryParse('$k');
          if (key != null && v is List) {
            result[key] = v
                .map((e) => (e as Map).cast<String, dynamic>())
                .toList(growable: false);
          }
        });
        return result;
      }
    }
    return null;
  }

  /// Tries to fetch today's meal; if it fails or offline, returns a local fallback
  /// formatted similarly to the remote response for UI compatibility.
  /// Tries network first; if it fails or offline, returns a local fallback for today.
  Future<Map<String, dynamic>?> getTodayMealWithFallback() async {
    try {
      // Send client date to avoid timezone drift on server-side selection
      final now = DateTime.now();
      final dayOnly = DateTime(now.year, now.month, now.day);
      final dateKey = dayOnly.toIso8601String().split('T').first; // YYYY-MM-DD
      final tzMinutes = now.timeZoneOffset.inMinutes;
      final uri = Uri.parse('$kApiBase/today').replace(queryParameters: {
        'date': dateKey,
        'tz_offset_minutes': '$tzMinutes',
      });
      if (kDebugMode) debugPrint('[SyncRepository] GET $uri');
      final resp = await http.get(uri, headers: _authHeaders()).timeout(const Duration(seconds: 10));
      if (kDebugMode) debugPrint('[SyncRepository] /today status: ${resp.statusCode}');
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final jsonMap = json.decode(resp.body) as Map<String, dynamic>;
        // Persist into meal history (composite key) – best-effort
        try {
          final meal = (jsonMap['meal'] as Map<String, dynamic>?) ?? {};
          final title = (meal['title'] as String?) ?? 'Meal';
          final type = ((jsonMap['type'] as String?) ?? '').toLowerCase();
          final isDetox = (meal['is_detox'] as bool?) ?? false;
          final ingredients = (meal['ingredients'] as List?)?.map((e) => '$e').toList() ?? <String>[];
          final steps = (meal['steps'] as String?) ?? '';
          final compositeKey = '${dateKey}_${type.toLowerCase()}';
          await _mealBox.put(
            compositeKey,
            MealEntry(
              date: dayOnly,
              title: title,
              type: type,
              isDetox: isDetox,
              ingredients: ingredients,
              steps: steps,
            ),
          );
          // Remove any legacy date-only key
          if (_mealBox.containsKey(dateKey)) {
            await _mealBox.delete(dateKey);
          }
        } catch (_) {}
        return jsonMap;
      }
    } catch (_) {
      // ignore and try offline fallback below
    }

    // Offline fallback: try to pick best from local for today
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final candidates = _mealBox.values
        .where((e) => e.date.year == today.year && e.date.month == today.month && e.date.day == today.day)
        .toList();
    if (candidates.isNotEmpty) {
      final best = _pickBestByTime(candidates);
      return {
        'day_number': today.day,
        'type': best.type,
        'label': 'Offline',
        'meal': {
          'title': best.title,
          'is_detox': best.isDetox,
          'ingredients': best.ingredients,
          'steps': best.steps,
        }
      };
    }
    return null;
  }

  MealEntry _pickBestByTime(List<MealEntry> items) {
    final hour = DateTime.now().hour;
    final want = hour < 11 ? 'breakfast' : hour < 16 ? 'lunch' : 'dinner';
    return items.firstWhere((e) => e.type.toLowerCase() == want, orElse: () => items.first);
  }
}
