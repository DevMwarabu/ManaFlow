import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import '../services/sync_repository.dart';

class WidgetService {
  static const String widgetProvider = 'com.example.manaflow_app.ManaflowWidgetProvider';
  static const String widgetNameAndroid = 'manaflow_widget';
  static const String widgetNameIOS = 'ManaflowWidget';
  static const String nextWidgetProvider = 'com.example.manaflow_app.NextMealWidgetProvider';
  static const String nextWidgetNameAndroid = 'next_meal_widget';
  static const String detoxWidgetNameAndroid = 'detox_widget';
  static const String weeklyWidgetNameAndroid = 'weekly_overview_widget';
  static const String shoppingWidgetNameAndroid = 'shopping_list_widget';
  static const String recipeWidgetNameAndroid = 'quick_recipe_widget';
  static const String trackerWidgetNameAndroid = 'meal_tracker_widget';

  static Future<void> init() async {
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      try {
        await HomeWidget.setAppGroupId('group.manaflow.app'); // iOS only, safe to call
      } catch (_) {}
      // Register background callback for refresh button
      try {
        HomeWidget.registerBackgroundCallback(backgroundCallback);
      } catch (_) {}
    }
  }

  static Future<void> updateDetoxWidget() async {
    try {
      // Determine detox day: if today's breakfast is marked detox in either /today or /days cache
      bool isDetox = false;
      String tip = 'Hydrate well and rest.';
      try {
        final today = await SyncRepository.I.getTodayMealWithFallback();
        final meal = (today?['meal'] as Map<String, dynamic>?) ?? {};
        final type = (today?['type'] as String?)?.toLowerCase();
        final detox = (meal['is_detox'] as bool?) ?? false;
        // Consider detox day if breakfast is detox (common convention)
        isDetox = detox || type == 'breakfast' && detox;
      } catch (_) {}
      await HomeWidget.saveWidgetData<bool>('detox_today', isDetox);
      await HomeWidget.saveWidgetData<String>('detox_tip', tip);
      await HomeWidget.updateWidget(name: detoxWidgetNameAndroid, iOSName: 'DetoxWidget');
    } catch (_) {}
  }

  static Future<void> updateWeeklyOverviewWidget() async {
    try {
      final days = await SyncRepository.I.getDaysProgram();
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final buf = StringBuffer();
      for (int i = 0; i < 7; i++) {
        final d = start.add(Duration(days: i));
        final dn = d.day; // assuming day_number tracks month day from API seed
        final label = _dayLabel(d.weekday);
        final meals = days[dn] ?? const [];
        if (buf.isNotEmpty) buf.write(' • ');
        if (meals.isEmpty) {
          buf.write('$label —');
        } else {
          buf.write('$label B/L/D');
        }
      }
      final text = buf.toString();
      await HomeWidget.saveWidgetData<String>('week_summary', text.isEmpty ? 'Week overview unavailable' : text);
      await HomeWidget.updateWidget(name: weeklyWidgetNameAndroid, iOSName: 'WeeklyOverviewWidget');
    } catch (_) {}
  }

  static Future<void> updateShoppingListWidget() async {
    try {
      final days = await SyncRepository.I.getDaysProgram();
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final end = start.add(const Duration(days: 7));
      final Map<String, int> tally = {};
      for (int i = 0; i <= end.difference(start).inDays; i++) {
        final d = start.add(Duration(days: i));
        final dn = d.day;
        final meals = days[dn] ?? const [];
        for (final m in meals) {
          final list = (m['ingredients'] as List?)?.map((e) => '$e').toList() ?? const <String>[];
          for (final ing in list) {
            final key = ing.trim().toLowerCase();
            if (key.isEmpty) continue;
            tally[key] = (tally[key] ?? 0) + 1;
          }
        }
      }
      final items = tally.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      final lines = items.take(10).map((e) => '${_titleCase(e.key)} x${e.value}').toList();
      final text = lines.isEmpty ? 'No items. Open app to generate.' : lines.join('\n');
      await HomeWidget.saveWidgetData<String>('shop_items', text);
      await HomeWidget.updateWidget(name: shoppingWidgetNameAndroid, iOSName: 'ShoppingListWidget');
    } catch (_) {}
  }

  static Future<void> updateQuickRecipeWidget() async {
    try {
      String title = 'Recipe';
      String steps = 'Tap to open';
      try {
        final today = await SyncRepository.I.getTodayMealWithFallback();
        final meal = (today?['meal'] as Map<String, dynamic>?) ?? {};
        title = (meal['title'] as String?) ?? title;
        final s = (meal['steps'] as String?) ?? '';
        if (s.isNotEmpty) {
          final lines = s.split('\n');
          steps = lines.take(5).join('\n');
        }
      } catch (_) {}
      await HomeWidget.saveWidgetData<String>('recipe_title', title);
      await HomeWidget.saveWidgetData<String>('recipe_steps', steps);
      await HomeWidget.updateWidget(name: recipeWidgetNameAndroid, iOSName: 'QuickRecipeWidget');
    } catch (_) {}
  }

  static Future<void> updateMealTrackerWidget() async {
    try {
      await HomeWidget.updateWidget(name: trackerWidgetNameAndroid, iOSName: 'MealTrackerWidget');
    } catch (_) {}
  }

  static Future<void> toggleMealTracker(String type) async {
    try {
      final key = type == 'breakfast' ? 'track_b' : type == 'lunch' ? 'track_l' : 'track_d';
      final current = await HomeWidget.getWidgetData<bool>(key) ?? false;
      await HomeWidget.saveWidgetData<bool>(key, !current);
      await updateMealTrackerWidget();
    } catch (_) {}
  }
  static Future<void> updateTodayMeal({
    required String title,
    required String type,
    required bool isDetox,
  }) async {
    try {
      await HomeWidget.saveWidgetData<String>('meal_title', title);
      await HomeWidget.saveWidgetData<String>('meal_type', type);
      await HomeWidget.saveWidgetData<bool>('meal_detox', isDetox);
      await HomeWidget.updateWidget(
        name: widgetNameAndroid,
        iOSName: widgetNameIOS,
      );
    } catch (_) {}
  }

  static Future<void> updateNextMeal() async {
    try {
      final now = DateTime.now();
      // Define meal times
      DateTime timeFor(String type) {
        switch (type) {
          case 'breakfast':
            return DateTime(now.year, now.month, now.day, 8, 0);
          case 'lunch':
            return DateTime(now.year, now.month, now.day, 13, 0);
          case 'dinner':
          default:
            return DateTime(now.year, now.month, now.day, 19, 0);
        }
      }

      String nextType;
      if (now.isBefore(timeFor('breakfast'))) {
        nextType = 'breakfast';
      } else if (now.isBefore(timeFor('lunch'))) {
        nextType = 'lunch';
      } else if (now.isBefore(timeFor('dinner'))) {
        nextType = 'dinner';
      } else {
        // After dinner -> next day's breakfast
        nextType = 'breakfast';
      }

      // Try to get a title from API (best effort)
      String title = 'Tap to open app';
      try {
        final json = await SyncRepository.I.getTodayMealWithFallback();
        final jType = (json?['type'] as String?)?.toLowerCase();
        final meal = (json?['meal'] as Map<String, dynamic>?) ?? {};
        if (jType == nextType) {
          title = (meal['title'] as String?) ?? title;
        }
      } catch (_) {}

      // Countdown
      DateTime target = timeFor(nextType);
      if (!now.isBefore(target)) {
        // move to next day breakfast at 08:00
        target = DateTime(now.year, now.month, now.day, 8, 0).add(const Duration(days: 1));
        nextType = 'breakfast';
      }
      final diff = target.difference(now);
      final hours = diff.inHours;
      final minutes = diff.inMinutes.remainder(60);
      final countdown = hours > 0 ? 'In ${hours}h ${minutes}m' : 'In ${minutes}m';

      await HomeWidget.saveWidgetData<String>('next_title', title);
      await HomeWidget.saveWidgetData<String>('next_type', nextType);
      await HomeWidget.saveWidgetData<String>('next_countdown', countdown);
      await HomeWidget.updateWidget(
        name: nextWidgetNameAndroid,
        iOSName: 'NextMealWidget',
      );
    } catch (_) {}
  }

  static String _dayLabel(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
      default:
        return 'Sun';
    }
  }

  static String _titleCase(String s) => s.isEmpty
      ? s
      : s.split(' ').map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
}

// Must be a top-level or static function
Future<void> backgroundCallback(Uri? data) async {
  try {
    final path = data?.toString() ?? '';
    if (path.contains('refresh_next')) {
      await WidgetService.updateNextMeal();
    } else if (path.contains('refresh_detox')) {
      await WidgetService.updateDetoxWidget();
    } else if (path.contains('refresh_weekly')) {
      await WidgetService.updateWeeklyOverviewWidget();
    } else if (path.contains('refresh_shopping')) {
      await WidgetService.updateShoppingListWidget();
    } else if (path.contains('refresh_recipe')) {
      await WidgetService.updateQuickRecipeWidget();
    } else if (path.contains('toggle_tracker')) {
      final uri = data ?? Uri();
      final type = uri.queryParameters['type'] ?? 'breakfast';
      await WidgetService.toggleMealTracker(type);
    } else {
      final jsonMap = await SyncRepository.I.getTodayMealWithFallback();
      if (jsonMap != null) {
        final meal = (jsonMap['meal'] as Map<String, dynamic>?) ?? {};
        final title = (meal['title'] as String?) ?? 'Meal';
        final type = ((jsonMap['type'] as String?) ?? '').toLowerCase();
        final isDetox = (meal['is_detox'] as bool?) ?? false;
        await WidgetService.updateTodayMeal(title: title, type: type, isDetox: isDetox);
      }
    }
  } catch (_) {}
}
