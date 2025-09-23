import 'package:flutter/material.dart';
import '../models/meal_entry.dart';
import 'recipe_edit_screen.dart';

class RecipeViewerScreen extends StatelessWidget {
  const RecipeViewerScreen({super.key, required this.meal});
  final MealEntry meal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(meal.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Recipe',
            onPressed: () async {
              final res = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => RecipeEditScreen(initial: meal),
                ),
              );
              if (res == true && context.mounted) {
                Navigator.of(context).maybePop(true);
              }
            },
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.primary.withOpacity(0.15),
                child: Icon(Icons.restaurant_menu, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  meal.title,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              if (meal.isDetox)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.green.shade600),
                  ),
                  child: Row(children: const [Icon(Icons.grass, size: 16, color: Colors.green), SizedBox(width: 6), Text('Detox')]),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(meal.type)),
            ],
          ),
          const SizedBox(height: 16),
          if (meal.ingredients.isNotEmpty) ...[
            Text('Ingredients', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...meal.ingredients.map((e) => Row(
                  children: [
                    const Icon(Icons.check, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(e)),
                  ],
                )),
            const SizedBox(height: 16),
          ],
          if (meal.steps.isNotEmpty) ...[
            Text('Steps', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(meal.steps),
          ],
        ],
      ),
    );
  }
}
