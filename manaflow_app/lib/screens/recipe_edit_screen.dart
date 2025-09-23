import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/meal_entry.dart';
import '../services/sync_repository.dart';
import '../services/widget_service.dart';

class RecipeEditScreen extends StatefulWidget {
  const RecipeEditScreen({super.key, required this.initial});

  final MealEntry initial;

  @override
  State<RecipeEditScreen> createState() => _RecipeEditScreenState();
}

class _RecipeEditScreenState extends State<RecipeEditScreen> {
  late final TextEditingController _title;
  late final TextEditingController _ingredients;
  late final TextEditingController _steps;
  late bool _isDetox;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.initial.title);
    _ingredients = TextEditingController(text: widget.initial.ingredients.join(', '));
    _steps = TextEditingController(text: widget.initial.steps);
    _isDetox = widget.initial.isDetox;
  }

  @override
  void dispose() {
    _title.dispose();
    _ingredients.dispose();
    _steps.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    final steps = _steps.text.trim();
    final ingredients = _ingredients.text
        .split(RegExp(r"[\n,]"))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a title')));
      return;
    }

    setState(() => _saving = true);
    try {
      final ok = await SyncRepository.I.upsertMeal(
        date: widget.initial.date,
        type: widget.initial.type,
        title: title,
        isDetox: _isDetox,
        ingredients: ingredients,
        steps: steps,
      );
      if (ok) {
        // If editing today, refresh widgets best-effort
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final editedDay = DateTime(widget.initial.date.year, widget.initial.date.month, widget.initial.date.day);
        if (editedDay == today) {
          await WidgetService.updateTodayMeal(
            title: title,
            type: widget.initial.type.toLowerCase(),
            isDetox: _isDetox,
          );
          await WidgetService.updateQuickRecipeWidget();
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Recipe saved.')));
        Navigator.of(context).pop(true);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to save. Check connection.')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final df = DateFormat('yyyy-MM-dd');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Recipe'),
        actions: [
          IconButton(onPressed: _saving ? null : _save, icon: const Icon(Icons.save)),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _saving,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('${df.format(widget.initial.date)} • ${widget.initial.type.toUpperCase()}', style: theme.textTheme.labelLarge),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              value: _isDetox,
              onChanged: (v) => setState(() => _isDetox = v),
              title: const Text('Detox'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _ingredients,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Ingredients (comma or newline separated)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _steps,
              maxLines: 8,
              decoration: const InputDecoration(labelText: 'Steps', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save),
              label: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
