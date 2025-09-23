import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/meal_entry.dart';
import 'screens/calendar_screen.dart';
import 'screens/recipe_viewer_screen.dart';
import 'screens/recipe_edit_screen.dart';
import 'screens/shopping_list_screen.dart';
import 'services/sync_repository.dart';
import 'services/widget_service.dart';
import 'widgets/reminder_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(MealEntryAdapter());
  await Hive.openBox<MealEntry>('meal_history');
  await Hive.openBox('days_program');
  // Migration state flags
  await Hive.openBox('migration_state');
  // Initialize repository (offline-first)
  SyncRepository.init(
    Hive.box<MealEntry>('meal_history'),
    Hive.box('days_program'),
  );
  // Initialize home widgets (Android/iOS)
  await WidgetService.init();
  // One-time local cleanup: prune duplicate meals (YYYY-MM-DD + type)
  // ignore: unawaited_futures
  SyncRepository.I.pruneMealHistoryDuplicates();
  // Trigger one-time data migration to backend/MySQL (best-effort, non-blocking)
  // We don't await this to keep startup snappy; the repository handles retries.
  // If you want to await, convert to: await SyncRepository.I.runOneTimeMigrationIfNeeded();
  // ignore: unawaited_futures
  SyncRepository.I.runOneTimeMigrationIfNeeded();
  // Migration: remove legacy date-only keys if corresponding composite keys exist
  try {
    final box = Hive.box<MealEntry>('meal_history');
    final keys = box.keys.toList(growable: false);
    for (final k in keys) {
      if (k is String && !k.contains('_')) {
        // Legacy key (either ISO string like 2025-09-22T00:00:00.000 or day-only like 2025-09-22)
        final dayPart = k.contains('T') ? k.split('T').first : k;
        final datePrefix = '${dayPart}_';
        final hasComposite = box.keys.any((other) => other is String && other.startsWith(datePrefix));
        if (hasComposite) {
          await box.delete(k);
        }
      }
    }
  } catch (_) {
    // best-effort migration
  }
  runApp(const ManaFlowApp());
}

class ManaFlowApp extends StatelessWidget {
  const ManaFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ManaFlow',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.tealAccent,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F1115),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F1115),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF151922),
          indicatorColor: Colors.tealAccent.withOpacity(0.2),
          labelTextStyle: WidgetStateProperty.all(const TextStyle(color: Colors.white)),
          iconTheme: WidgetStateProperty.all(const IconThemeData(color: Colors.white)),
        ),
        cardColor: const Color(0xFF151922),
        dividerColor: Colors.white24,
        textTheme: ThemeData.dark().textTheme.apply(
              bodyColor: Colors.white,
              displayColor: Colors.white,
            ),
      ),
      themeMode: ThemeMode.dark,
      home: const HomeShell(),
    );
  }
}


class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  final _pages = const [
    TodayMealScreen(),
    CalendarScreen(),
    ShoppingListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today), label: 'Today'),
          NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Calendar'),
          NavigationDestination(icon: Icon(Icons.shopping_cart), label: 'Shopping'),
        ],
      ),
    );
  }
}

class TodayMealScreen extends StatefulWidget {
  const TodayMealScreen({super.key});

  @override
  State<TodayMealScreen> createState() => _TodayMealScreenState();
}

class _TodayMealScreenState extends State<TodayMealScreen> {
  bool loading = false;
  String? error;
  Map<String, dynamic>? mealData;

  Future<void> fetchTodayMeal() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final jsonMap = await SyncRepository.I.getTodayMealWithFallback();
      if (jsonMap != null) {
        setState(() => mealData = jsonMap);
        // Update home widget with the latest meal
        try {
          final meal = (jsonMap['meal'] as Map<String, dynamic>?) ?? {};
          final title = (meal['title'] as String?) ?? 'Meal';
          final type = ((jsonMap['type'] as String?) ?? '').toLowerCase();
          final isDetox = (meal['is_detox'] as bool?) ?? false;
          await WidgetService.updateTodayMeal(title: title, type: type, isDetox: isDetox);
        } catch (_) {}
      } else {
        setState(() => error = 'Offline and no cached meal yet.');
      }
    } catch (e) {
      setState(() => error = 'Failed to connect: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ManaFlow – Today\'s Meal'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: loading ? null : fetchTodayMeal,
              icon: const Icon(Icons.today),
              label: const Text("Today's Meal"),
            ),
            const SizedBox(height: 16),
            if (loading) const LinearProgressIndicator(),
            if (error != null) ...[
              Text(error!, style: const TextStyle(color: Colors.red)),
            ] else if (mealData != null) ...[
              _MealCard(
                data: mealData!,
                onEdited: () async {
                  // Re-fetch today and inform user
                  await fetchTodayMeal();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Recipe updated.')),
                    );
                  }
                },
              ),
            ] else ...[
              const Text('Tap the button to fetch your time-aware meal.'),
            ],
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            const ReminderWidget(),
            const SizedBox(height: 16),
            Text('Recent meals', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ValueListenableBuilder(
              valueListenable: Hive.box<MealEntry>('meal_history').listenable(),
              builder: (context, Box<MealEntry> box, _) {
                final now = DateTime.now();
                final all = box.values.toList(growable: false);
                // De-duplicate by composite key (YYYY-MM-DD + type)
                final byKey = <String, MealEntry>{};
                for (final e in all) {
                  final dayOnly = DateTime(e.date.year, e.date.month, e.date.day);
                  final dateKey = dayOnly.toIso8601String().split('T').first;
                  final key = '${dateKey}_${e.type.toLowerCase()}';
                  final prev = byKey[key];
                  if (prev == null) {
                    byKey[key] = e;
                  } else {
                    // Keep the one with later computed datetime (based on meal type time)
                    if (_dateTimeWithType(e).isAfter(_dateTimeWithType(prev))) {
                      byKey[key] = e;
                    }
                  }
                }
                final list = byKey.values.toList(growable: false);
                // Sort by date-time including meal type time, newest first
                list.sort((a, b) => _dateTimeWithType(b).compareTo(_dateTimeWithType(a)));
                // Past only
                final past = list.where((e) => _dateTimeWithType(e).isBefore(now)).toList();
                final recent = past.take(5).toList();
                if (recent.isEmpty) {
                  return const Text('No recent meals yet.');
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recent.length,
                  separatorBuilder: (_, __) => const Divider(height: 16),
                  itemBuilder: (context, index) {
                    final e = recent[index];
                    final dt = _dateTimeWithType(e);
                    final icon = _iconForType(e.type);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                        child: Icon(icon, color: Theme.of(context).colorScheme.primary),
                      ),
                      title: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${_labelForType(e.type)} • ${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}'),
                      trailing: e.isDetox ? const Icon(Icons.grass, color: Colors.green) : null,
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Helpers for the "Recent meals" list
  DateTime _dateTimeWithType(MealEntry e) {
    final t = _timeForType(e.type);
    return DateTime(e.date.year, e.date.month, e.date.day, t.hour, t.minute);
  }

  TimeOfDay _timeForType(String type) {
    switch (type.toLowerCase()) {
      case 'breakfast':
        return const TimeOfDay(hour: 8, minute: 0);
      case 'lunch':
        return const TimeOfDay(hour: 13, minute: 0);
      case 'dinner':
        return const TimeOfDay(hour: 19, minute: 0);
      default:
        return const TimeOfDay(hour: 12, minute: 0);
    }
  }

  String _labelForType(String type) {
    switch (type.toLowerCase()) {
      case 'breakfast':
        return 'Breakfast';
      case 'lunch':
        return 'Lunch';
      case 'dinner':
        return 'Dinner';
      default:
        return type;
    }
  }

  IconData _iconForType(String type) {
    switch (type.toLowerCase()) {
      case 'breakfast':
        return Icons.free_breakfast;
      case 'lunch':
        return Icons.lunch_dining;
      case 'dinner':
        return Icons.dinner_dining;
      default:
        return Icons.restaurant_menu;
    }
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.data, this.onEdited});
  final Map<String, dynamic> data;
  final VoidCallback? onEdited;

  @override
  Widget build(BuildContext context) {
    final meal = data['meal'] as Map<String, dynamic>?;
    final ingredients = (meal?['ingredients'] as List?)?.cast<dynamic>() ?? [];
    final isDetox = (meal?['is_detox'] as bool?) ?? false;
    final type = (data['type'] as String?)?.toLowerCase() ?? '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    meal?['title'] ?? 'No meal',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (isDetox)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('Detox 🌱'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Day ${data['day_number']} • ${data['label'] ?? ''} • ${data['type']}'),
            const Divider(height: 24),
            const Text('Ingredients', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ingredients.map((e) => Chip(label: Text('$e'))).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Steps', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(meal?['steps'] ?? ''),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () {
                    final entry = MealEntry(
                      date: today,
                      title: (meal?['title'] as String?) ?? 'Meal',
                      type: type,
                      isDetox: isDetox,
                      ingredients: ingredients.map((e) => '$e').toList(),
                      steps: (meal?['steps'] as String?) ?? '',
                    );
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => RecipeViewerScreen(meal: entry)),
                    );
                  },
                  icon: const Icon(Icons.menu_book),
                  label: const Text('View'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: type.isEmpty
                      ? null
                      : () async {
                          final entry = MealEntry(
                            date: today,
                            title: (meal?['title'] as String?) ?? 'Meal',
                            type: type,
                            isDetox: isDetox,
                            ingredients: ingredients.map((e) => '$e').toList(),
                            steps: (meal?['steps'] as String?) ?? '',
                          );
                          final ok = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(builder: (_) => RecipeEditScreen(initial: entry)),
                          );
                          if (ok == true) {
                            onEdited?.call();
                          }
                        },
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
