import 'package:flutter/material.dart';

class ReminderWidget extends StatefulWidget {
  const ReminderWidget({super.key});

  @override
  State<ReminderWidget> createState() => _ReminderWidgetState();
}

class _ReminderWidgetState extends State<ReminderWidget> {
  bool breakfastOn = false;
  bool lunchOn = false;
  bool dinnerOn = false;
  bool detoxOn = false;

  TimeOfDay breakfastTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay lunchTime = const TimeOfDay(hour: 13, minute: 0);
  TimeOfDay dinnerTime = const TimeOfDay(hour: 19, minute: 0);

  Future<void> _pickTime(BuildContext context, String type) async {
    final initial = switch (type) {
      'breakfast' => breakfastTime,
      'lunch' => lunchTime,
      _ => dinnerTime,
    };
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    setState(() {
      switch (type) {
        case 'breakfast':
          breakfastTime = picked;
          break;
        case 'lunch':
          lunchTime = picked;
          break;
        case 'dinner':
          dinnerTime = picked;
          break;
      }
    });
  }

  Widget _row({required String label, required IconData icon, required Color color, required bool value, required void Function(bool) onChanged, required TimeOfDay time, required void Function() onPick}) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: color.withOpacity(0.15), child: Icon(icon, color: color)),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
          Text('${time.format(context)}', style: theme.textTheme.bodyMedium),
          const SizedBox(width: 10),
          TextButton.icon(onPressed: onPick, icon: const Icon(Icons.schedule), label: const Text('Time')),
          const SizedBox(width: 8),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Reminders', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        _row(
          label: 'Breakfast',
          icon: Icons.free_breakfast,
          color: Colors.orange.shade400,
          value: breakfastOn,
          onChanged: (v) => setState(() => breakfastOn = v),
          time: breakfastTime,
          onPick: () => _pickTime(context, 'breakfast'),
        ),
        const SizedBox(height: 8),
        _row(
          label: 'Lunch',
          icon: Icons.lunch_dining,
          color: Colors.blue.shade400,
          value: lunchOn,
          onChanged: (v) => setState(() => lunchOn = v),
          time: lunchTime,
          onPick: () => _pickTime(context, 'lunch'),
        ),
        const SizedBox(height: 8),
        _row(
          label: 'Dinner',
          icon: Icons.dinner_dining,
          color: Colors.purple.shade400,
          value: dinnerOn,
          onChanged: (v) => setState(() => dinnerOn = v),
          time: dinnerTime,
          onPick: () => _pickTime(context, 'dinner'),
        ),
        const SizedBox(height: 8),
        _row(
          label: 'Detox',
          icon: Icons.grass,
          color: Colors.green.shade500,
          value: detoxOn,
          onChanged: (v) => setState(() => detoxOn = v),
          time: breakfastTime,
          onPick: () => _pickTime(context, 'breakfast'),
        ),
        const SizedBox(height: 6),
        Text(
          'Note: Scheduling is not enabled yet. This widget captures preferences only.',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.7)),
        ),
      ],
    );
  }
}
