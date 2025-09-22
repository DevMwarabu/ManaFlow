import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';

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

  final Box<MealEntry> _mealBox;
  final Box _daysBox; // stores: {'fetched_at': epoch_ms, 'days': Map<int, List<Map>>}


  /// Returns the 30-day program as a map of day_number -> list of meals.
  /// If forceRefresh is false, tries cache first; otherwise fetches remote and caches.
  Future<Map<int, List<Map<String, dynamic>>>> getDaysProgram({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = _readCachedDays();
      if (cached != null) return cached;
    }

    try {
      final resp = await http
          .get(Uri.parse('$kApiBase/days'))
          .timeout(const Duration(seconds: 10));
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final list = json.decode(resp.body) as List;
        final map = <int, List<Map<String, dynamic>>>{};
        for (final d in list) {
          final dd = (d as Map).cast<String, dynamic>();
          final dn = (dd['day_number'] as num).toInt();
          final meals = ((dd['meals'] as List?) ?? [])
              .map((e) => (e as Map).cast<String, dynamic>())
              .toList();
          map[dn] = meals;
        }
        await _daysBox.put('v1', {
          'fetched_at': DateTime.now().millisecondsSinceEpoch,
          'days': map,
        });
        return map;
      }
    } catch (_) {
      // ignore and fall back
    }

    return _readCachedDays() ?? <int, List<Map<String, dynamic>>>{};
  }

  Map<int, List<Map<String, dynamic>>>? _readCachedDays() {
    final cached = _daysBox.get('v1');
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
  Future<Map<String, dynamic>?> getTodayMealWithFallback() async {
    try {
      final resp = await http
          .get(Uri.parse('$kApiBase/today'))
          .timeout(const Duration(seconds: 10));
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final jsonMap = json.decode(resp.body) as Map<String, dynamic>;
        // Persist into meal history (composite key) – best-effort
        try {
          final meal = (jsonMap['meal'] as Map<String, dynamic>?) ?? {};
          final title = (meal['title'] as String?) ?? 'Meal';
          final type = (jsonMap['type'] as String?) ?? '';
          final isDetox = (meal['is_detox'] as bool?) ?? false;
          final ingredients = (meal['ingredients'] as List?)?.map((e) => '$e').toList() ?? <String>[];
          final steps = (meal['steps'] as String?) ?? '';
          final now = DateTime.now();
          final dayOnly = DateTime(now.year, now.month, now.day);
          final dateKey = dayOnly.toIso8601String().split('T').first; // YYYY-MM-DD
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
      // fall through to offline
    }

    // Offline fallback: try to pick best from local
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
