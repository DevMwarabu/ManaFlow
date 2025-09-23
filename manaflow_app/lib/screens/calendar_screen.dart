import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

import '../models/meal_entry.dart';
import '../services/sync_repository.dart';
import 'recipe_viewer_screen.dart';
import 'recipe_edit_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final Box<MealEntry> _box;
  bool _syncing = false;
  Map<int, List<Map<String, dynamic>>>? _daysCache; // day_number -> meals
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _sheetOpen = false;
  final CalendarController _controller = CalendarController();

  @override
  void initState() {
    super.initState();
    _box = Hive.box<MealEntry>('meal_history');
    // Auto-sync on first open if there are no entries
    if (_box.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_syncing) {
          _syncVisibleMonth();
        }
      });
    }
  }

  Future<void> _showDayDetails(BuildContext context, DateTime date) async {
    // Ensure we have meals for the tapped date from the API before showing the sheet
    await _ensureMealsForDate(date);

    // Use a placeholder entry for the tapped day; the sheet will render all
    // meals for that date and highlight the current one if applicable.
    final placeholder = MealEntry(
      date: DateTime(date.year, date.month, date.day),
      title: '',
      type: '',
      isDetox: false,
      ingredients: const [],
      steps: '',
    );
    // Defer to end of this frame and use Scaffold's context to avoid navigator issues
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final rootCtx = _scaffoldKey.currentContext ?? context;
      if (mounted && !_sheetOpen) _showDetails(rootCtx, placeholder);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Default to Month view (allow switching to Day view)
    final width = MediaQuery.of(context).size.width;
    const view = CalendarView.month;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('Meal Calendar'),
        actions: [
          IconButton(
            tooltip: 'Sync All Meals',
            onPressed: _syncing ? null : _syncAll,
            icon: _syncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: _box.listenable(),
        builder: (context, Box<MealEntry> box, _) {
          final entries = box.values.toList(growable: false);
          final dataSource = _MealCalendarDataSource(entries);

          final theme = Theme.of(context);
          return Column(
            children: [
              // Legend
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _legend(theme, Icons.free_breakfast, 'Breakfast', Colors.orange.shade300),
                    _legend(theme, Icons.lunch_dining, 'Lunch', Colors.blue.shade300),
                    _legend(theme, Icons.dinner_dining, 'Dinner', Colors.purple.shade300),
                    _legend(theme, Icons.grass, 'Detox', Colors.green.shade300),
                  ],
                ),
              ),
              const Divider(height: 1),
              if (entries.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                  child: Row(
                    children: const [
                      Icon(Icons.info_outline),
                      SizedBox(width: 8),
                      Expanded(child: Text('No meals saved yet. Tap “Today’s Meal” on the Today tab to record today, then it appears here.')),
                    ],
                  ),
                ),
              Expanded(
                child: SfCalendar(
                  // Month by default; allow switching to Day
                  view: view,
                  allowedViews: const [CalendarView.month, CalendarView.day],
                  controller: _controller,
                  initialSelectedDate: DateTime.now(),
                  showNavigationArrow: true,
                  allowViewNavigation: true,
                  showDatePickerButton: true,
                  dataSource: dataSource,
                  showCurrentTimeIndicator: true,
                  todayHighlightColor: Theme.of(context).colorScheme.primary,
                  // Prevent blue selection box when tapping a date
                  selectionDecoration: const BoxDecoration(color: Colors.transparent),
                  headerStyle: CalendarHeaderStyle(
                    textAlign: TextAlign.center,
                    textStyle: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ) ?? const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  viewHeaderStyle: ViewHeaderStyle(
                    dayTextStyle: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700) ??
                        const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    dateTextStyle: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700) ??
                        const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  appointmentTextStyle: theme.textTheme.bodySmall?.copyWith(color: Colors.white) ??
                      const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                  monthViewSettings: MonthViewSettings(
                    // We'll render our own compact dots via monthCellBuilder
                    appointmentDisplayMode: MonthAppointmentDisplayMode.none,
                    showAgenda: width < 600,
                    agendaItemHeight: 56,
                    agendaStyle: AgendaStyle(
                      appointmentTextStyle: theme.textTheme.bodyMedium,
                      dateTextStyle: theme.textTheme.titleMedium,
                    ),
                    monthCellStyle: MonthCellStyle(
                      textStyle: theme.textTheme.labelMedium?.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                      trailingDatesTextStyle: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.38),
                      ),
                    ),
                  ),
                  timeSlotViewSettings: const TimeSlotViewSettings(
                    timeIntervalHeight: 56,
                  ),
                  onViewChanged: (details) async {
                    // When user navigates between months, populate entries for the visible range.
                    await _ensureMealsForVisible(details.visibleDates);
                  },
                  onTap: (details) {
                    // Always show bottom sheet for the tapped day (even if no appointments)
                    if (details.targetElement == CalendarElement.calendarCell ||
                        details.targetElement == CalendarElement.viewHeader ||
                        details.targetElement == CalendarElement.agenda) {
                      final d = details.date;
                      if (d != null) {
                        _showDayDetails(context, DateTime(d.year, d.month, d.day));
                      }
                    }
                  },
                  onLongPress: (details) {
                    final d = details.date;
                    if (d != null) {
                      _showDayDetails(context, DateTime(d.year, d.month, d.day));
                    }
                  },
                  appointmentBuilder: (context, details) {
                    final MealEntry entry = details.appointments.first as MealEntry;
                    final color = _entryColor(entry);
                    final tooltip = '${entry.title} • ${entry.type}${entry.isDetox ? ' • Detox' : ''}';

                    final isDayView = _controller.view == CalendarView.day;
                    if (isDayView) {
                      // Rich appointment with icon + text for Day view
                      return Tooltip(
                        message: tooltip,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            border: Border.all(color: color.withOpacity(0.6)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_entryIcon(entry), size: 16, color: color),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  entry.title,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: color.darken(0.2), fontWeight: FontWeight.w700),
                                ),
                              ),
                              if (entry.isDetox) ...[
                                const SizedBox(width: 6),
                                Icon(Icons.grass, size: 14, color: Colors.green.shade600),
                              ]
                            ],
                          ),
                        ),
                      );
                    }

                    // Compact bar for Month view (appointments shown vertically if ever displayed)
                    return Tooltip(
                      message: tooltip,
                      child: Container(
                        width: 26,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(3),
                          boxShadow: [
                            BoxShadow(
                              color: color.withOpacity(0.35),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  monthCellBuilder: (context, details) {
                    // Indicator dots for days that have entries
                    final date = details.date;
                    final has = entries.any((e) => _isSameDate(e.date, date));
                    final base = theme.colorScheme.surface;
                    final selected = _isSameDate(date, DateTime.now());
                    return Container(
                      margin: const EdgeInsets.all(2),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: selected ? theme.colorScheme.primary.withOpacity(0.06) : base,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text('${date.day}', style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                          const Spacer(),
                          if (has)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _dot(Colors.orange.shade400),
                                _dot(Colors.blue.shade400),
                                _dot(Colors.purple.shade400),
                                if (entries.any((e) => _isSameDate(e.date, date) && e.isDetox)) _dot(Colors.green.shade400),
                              ],
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDetails(BuildContext context, MealEntry tapped) {
    final theme = Theme.of(context);
    final date = DateTime(tapped.date.year, tapped.date.month, tapped.date.day);
    final meals = _mealsForDate(date);
    final currentType = _currentMealTypeFor(date);
    // Reorder to put current meal first if today
    final List<MealEntry> mealsList = List.of(meals);
    if (currentType != null) {
      final first = mealsList.where((m) => m.type.toLowerCase() == currentType).toList();
      final rest = mealsList.where((m) => m.type.toLowerCase() != currentType).toList();
      mealsList
        ..clear()
        ..addAll(first)
        ..addAll(rest);
    }

    _sheetOpen = true;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: theme.colorScheme.surface,
      builder: (ctx) {
        return FractionallySizedBox(
          heightFactor: 0.85,
          child: SafeArea(
            child: ListView(
              primary: false,
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_month, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    if (currentType != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            Icon(_iconForType(currentType), size: 16, color: theme.colorScheme.primary),
                            const SizedBox(width: 6),
                            Text('Current: ${_labelForType(currentType)}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                )),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (mealsList.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24, bottom: 24),
                    child: Row(
                      children: const [
                        Icon(Icons.info_outline),
                        SizedBox(width: 8),
                        Expanded(child: Text('No meals saved for this date.')),
                      ],
                    ),
                  )
                else
                  ...mealsList.map((m) => _mealCard(context, m, highlight: currentType != null && m.type.toLowerCase() == currentType)),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      if (mounted) setState(() => _sheetOpen = false);
    });
  }

  List<MealEntry> _mealsForDate(DateTime date) {
    final vals = _box.values.where((e) => _isSameDate(e.date, date)).toList();
    // Sort by breakfast, lunch, dinner order
    int order(String t) {
      switch (t.toLowerCase()) {
        case 'breakfast':
          return 0;
        case 'lunch':
          return 1;
        case 'dinner':
          return 2;
        default:
          return 3;
      }
    }
    vals.sort((a, b) => order(a.type).compareTo(order(b.type)));
    return vals;
  }

  String? _currentMealTypeFor(DateTime date) {
    final now = DateTime.now();
    if (!_isSameDate(now, date)) return null;
    final hour = now.hour;
    if (hour < 11) return 'breakfast';
    if (hour < 16) return 'lunch';
    return 'dinner';
  }

  IconData _iconForType(String type) => _entryIcon(MealEntry(date: DateTime.now(), title: '', type: type, isDetox: false, ingredients: const [], steps: ''));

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

  Widget _mealCard(BuildContext context, MealEntry entry, {bool highlight = false}) {
    final theme = Theme.of(context);
    final color = _entryColor(entry);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight ? theme.colorScheme.primary.withOpacity(0.06) : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: highlight ? theme.colorScheme.primary : theme.dividerColor.withOpacity(0.2)),
        boxShadow: highlight
            ? [
                BoxShadow(
                  color: theme.colorScheme.primary.withOpacity(0.18),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ]
            : [],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left accent bar when highlighted
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 4,
              decoration: BoxDecoration(
                color: highlight ? theme.colorScheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
                        child: Icon(_entryIcon(entry), color: color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(entry.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      if (highlight)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: theme.colorScheme.primary),
                          ),
                          child: Text('Now', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w800)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(children: [
                    Chip(label: Text(entry.type)),
                    const SizedBox(width: 6),
                    if (entry.isDetox)
                      Chip(
                        label: const Text('Detox'),
                        backgroundColor: Colors.green.shade100,
                      ),
                  ]),
                  const SizedBox(height: 8),
                  if (entry.ingredients.isNotEmpty) ...[
                    Text('Ingredients', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: entry.ingredients.map((e) => Chip(label: Text(e))).toList(),
                    ),
                  ],
                  if ((entry.steps).isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text('Steps', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(entry.steps),
                  ],
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Wrap(spacing: 8, children: [
                      TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => RecipeViewerScreen(meal: entry)),
                          );
                        },
                        icon: const Icon(Icons.menu_book),
                        label: const Text('View'),
                      ),
                      FilledButton.icon(
                        onPressed: () async {
                          final ok = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(builder: (_) => RecipeEditScreen(initial: entry)),
                          );
                          if (ok == true && mounted) {
                            // Close the sheet and notify parent
                            Navigator.of(context).pop();
                            final root = _scaffoldKey.currentContext;
                            if (root != null) {
                              ScaffoldMessenger.of(root).showSnackBar(
                                const SnackBar(content: Text('Recipe updated. Refreshing...')),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Color _entryColor(MealEntry entry) {
    switch (entry.type.toLowerCase()) {
      case 'breakfast':
        return Colors.orange.shade400;
      case 'lunch':
        return Colors.blue.shade400;
      case 'dinner':
        return Colors.purple.shade400;
      default:
        return entry.isDetox ? Colors.green.shade400 : Colors.teal.shade400;
    }
  }

  IconData _entryIcon(MealEntry entry) {
    switch (entry.type.toLowerCase()) {
      case 'breakfast':
        return Icons.free_breakfast;
      case 'lunch':
        return Icons.lunch_dining;
      case 'dinner':
        return Icons.dinner_dining;
      default:
        return entry.isDetox ? Icons.grass : Icons.restaurant_menu;
    }
  }

  Widget _dot(Color color) {
    return Container(
      width: 6,
      height: 6,
      margin: const EdgeInsets.only(right: 4, top: 2),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _legend(ThemeData theme, IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color.darken(0.2)),
          const SizedBox(width: 6),
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: color.darken(0.2))),
        ],
      ),
    );
  }

  Future<void> _loadDaysIfNeeded() async {
    if (_daysCache != null) return;
    final map = await SyncRepository.I.getDaysProgram();
    _daysCache = map;
  }

  Future<void> _ensureMealsForVisible(List<DateTime> dates) async {
    await _loadDaysIfNeeded();
    if (_daysCache == null) return;
    final box = Hive.box<MealEntry>('meal_history');
    final putMap = <String, MealEntry>{};
    for (final date in dates) {
      // Repeat program all year: map any calendar date to 30-day cycle
      final int dn = ((date.day - 1) % 30) + 1;
      final meals = _daysCache![dn] ?? const [];
      for (int i = 0; i < meals.length; i++) {
        final m = meals[i];
        final title = (m['title'] as String?) ?? 'Meal';
        final typeRaw = (m['type'] as String?) ?? '';
        final type = typeRaw.isNotEmpty ? typeRaw : _fallbackTypeByIndex(i);
        final isDetox = (m['is_detox'] as bool?) ?? false;
        final ingredients = (m['ingredients'] as List?)?.map((e) => '$e').toList() ?? <String>[];
        final steps = (m['steps'] as String?) ?? '';
        final entry = MealEntry(
          date: DateTime(date.year, date.month, date.day),
          title: title,
          type: type,
          isDetox: isDetox,
          ingredients: ingredients,
          steps: steps,
        );
        final dateKey = '${entry.date.year.toString().padLeft(4, '0')}-${entry.date.month.toString().padLeft(2, '0')}-${entry.date.day.toString().padLeft(2, '0')}';
        final key = '${dateKey}_${type.toLowerCase()}';
        putMap[key] = entry;
      }
    }
    if (putMap.isNotEmpty) {
      await box.putAll(putMap);
    }
  }

  Future<void> _ensureMealsForDate(DateTime date) async {
    await _loadDaysIfNeeded();
    if (_daysCache == null) return;
    final box = Hive.box<MealEntry>('meal_history');
    final dn = ((date.day - 1) % 30) + 1;
    final meals = _daysCache![dn] ?? const [];
    if (meals.isEmpty) return;
    final putMap = <String, MealEntry>{};
    for (int i = 0; i < meals.length; i++) {
      final m = meals[i];
      final title = (m['title'] as String?) ?? 'Meal';
      final typeRaw = (m['type'] as String?) ?? '';
      final type = typeRaw.isNotEmpty ? typeRaw : _fallbackTypeByIndex(i);
      final isDetox = (m['is_detox'] as bool?) ?? false;
      final ingredients = (m['ingredients'] as List?)?.map((e) => '$e').toList() ?? <String>[];
      final steps = (m['steps'] as String?) ?? '';
      final entry = MealEntry(
        date: DateTime(date.year, date.month, date.day),
        title: title,
        type: type,
        isDetox: isDetox,
        ingredients: ingredients,
        steps: steps,
      );
      final dateKey = '${entry.date.year.toString().padLeft(4, '0')}-${entry.date.month.toString().padLeft(2, '0')}-${entry.date.day.toString().padLeft(2, '0')}';
      final key = '${dateKey}_${type.toLowerCase()}';
      putMap[key] = entry;
    }
    if (putMap.isNotEmpty) {
      await box.putAll(putMap);
    }
  }

  String _fallbackTypeByIndex(int i) {
    if (i == 0) return 'breakfast';
    if (i == 1) return 'lunch';
    return 'dinner';
  }

  Future<void> _syncVisibleMonth() async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0);
    final dates = <DateTime>[];
    for (var d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
      dates.add(d);
    }
    await _ensureMealsForVisible(dates);
  }

  Future<void> _syncAll() async {
    setState(() => _syncing = true);
    try {
      await _loadDaysIfNeeded();
      await _syncVisibleMonth();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Synced meals for the visible month.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sync error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }
}

class _MealCalendarDataSource extends CalendarDataSource {
  _MealCalendarDataSource(List<MealEntry> entries) {
    appointments = entries;
  }

  @override
  DateTime getStartTime(int index) {
    final entry = appointments![index] as MealEntry;
    final base = entry.date;
    final time = _timeForType(entry.type);
    return DateTime(base.year, base.month, base.day, time.hour, time.minute);
  }

  @override
  DateTime getEndTime(int index) {
    final start = getStartTime(index);
    return start.add(const Duration(hours: 1));
  }

  @override
  String getSubject(int index) => (appointments![index] as MealEntry).title;

  @override
  Color getColor(int index) {
    final entry = appointments![index] as MealEntry;
    return entry.isDetox ? Colors.green.shade300 : Colors.blue.shade300;
  }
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

extension _ColorShade on Color {
  Color darken([double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }
}
