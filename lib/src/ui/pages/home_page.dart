import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/life_record.dart';
import '../../state/app_controller.dart';
import '../common.dart';
import '../record_editor.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(appControllerProvider);
    final now = DateTime.now();
    final today = controller.recordsForDay(now);
    final tasks = today.where((item) => item.type == RecordType.task).toList();
    final water = controller.totalForDay(RecordType.water, now);
    final calories = controller.totalForDay(RecordType.food, now);
    final spent = today
        .where(
          (item) =>
              item.type == RecordType.transaction &&
              item.details['choice'] != 'Income',
        )
        .fold<double>(0, (sum, item) => sum + (item.value ?? 0));
    final sleep = today
        .where((item) => item.type == RecordType.sleep)
        .map((item) => item.value ?? 0)
        .fold<double>(0, (a, b) => a + b);
    final habits = today
        .where((item) => item.type == RecordType.habit)
        .toList();
    final hour = now.hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 18
        ? 'Good afternoon'
        : 'Good evening';

    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        PageHeader(
          title: greeting,
          subtitle: DateFormat('EEEE, d MMMM yyyy').format(now),
          action: FilledButton.icon(
            onPressed: () => showQuickAdd(context),
            icon: const Icon(Icons.add),
            label: const Text('Quick add'),
          ),
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900
                ? 4
                : constraints.maxWidth >= 520
                ? 2
                : 1;
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: columns == 1 ? 2.6 : 1.55,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: <Widget>[
                MetricCard(
                  icon: Icons.water_drop_outlined,
                  label: 'Water',
                  value: '${water.toStringAsFixed(0)} ml',
                  detail: '${controller.settings.waterTargetMl} ml goal',
                  progress: water / controller.settings.waterTargetMl,
                  color: Colors.blue,
                ),
                MetricCard(
                  icon: Icons.restaurant_outlined,
                  label: 'Calories',
                  value: '${calories.toStringAsFixed(0)} kcal',
                  detail: '${controller.settings.calorieTarget} goal',
                  progress: calories / controller.settings.calorieTarget,
                  color: Colors.orange,
                ),
                MetricCard(
                  icon: Icons.bedtime_outlined,
                  label: 'Sleep',
                  value: sleep == 0
                      ? 'Not logged'
                      : '${sleep.toStringAsFixed(1)} h',
                  detail: 'Today',
                  color: Colors.indigo,
                ),
                MetricCard(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Spent today',
                  value:
                      '${controller.settings.currency} ${spent.toStringAsFixed(0)}',
                  detail:
                      '${habits.where((h) => h.isDone).length}/${habits.length} habits',
                  color: Colors.teal,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        SectionCard(
          title: 'Today',
          trailing: IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add reminder',
            onPressed: () => showRecordEditor(context, RecordType.task),
          ),
          child: tasks.isEmpty
              ? EmptyState(
                  icon: Icons.task_alt_rounded,
                  title: 'A clear day',
                  message: 'Add a reminder or task when something needs your attention.',
                  action: OutlinedButton.icon(
                    onPressed: () => showRecordEditor(context, RecordType.task),
                    icon: const Icon(Icons.add),
                    label: const Text('Add reminder'),
                  ),
                )
              : Column(
                  children: tasks
                      .take(6)
                      .map((item) => RecordTile(record: item))
                      .toList(),
                ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Recently logged',
          child: today.where((item) => item.type != RecordType.task).isEmpty
              ? const EmptyState(
                  icon: Icons.history_rounded,
                  title: 'Nothing logged yet',
                  message: 'Use Quick add to log water, food, spending, sleep, or anything else.',
                )
              : Column(
                  children: today
                      .where((item) => item.type != RecordType.task)
                      .take(8)
                      .map((item) => RecordTile(record: item, showType: true))
                      .toList(),
                ),
        ),
      ],
    );
  }
}
