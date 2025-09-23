import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/meal_entry.dart';

class ShoppingListScreen extends StatelessWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping List')),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<MealEntry>('meal_history').listenable(),
        builder: (context, Box<MealEntry> box, _) {
          final entries = box.values.toList(growable: false);
          if (entries.isEmpty) {
            return const Center(child: Text('No meals cached yet. Open Calendar or Today to populate.'));
          }
          // Aggregate next 7 days ingredients by item -> count
          final now = DateTime.now();
          final start = DateTime(now.year, now.month, now.day);
          final end = start.add(const Duration(days: 7));
          final weekMeals = entries.where((e) {
            final d = DateTime(e.date.year, e.date.month, e.date.day);
            return !d.isBefore(start) && !d.isAfter(end);
          }).toList();

          final Map<String, int> tally = {};
          for (final m in weekMeals) {
            for (final ing in m.ingredients) {
              final key = ing.trim().toLowerCase();
              tally[key] = (tally[key] ?? 0) + 1;
            }
          }
          final items = tally.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          if (items.isEmpty) {
            return const Center(child: Text('No ingredients found for the next 7 days.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final e = items[i];
              return ListTile(
                leading: const Icon(Icons.checklist_rtl),
                title: Text(_titleCase(e.key)),
                trailing: CircleAvatar(
                  radius: 12,
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.15),
                  child: Text('${e.value}', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _titleCase(String s) => s.isEmpty
      ? s
      : s.split(' ').map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
}
