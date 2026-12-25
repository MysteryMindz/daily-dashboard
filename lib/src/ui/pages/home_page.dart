import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/life_record.dart';
import '../../state/app_controller.dart';
import '../common.dart';
import '../record_editor.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomeState();
}

class _HomeState extends ConsumerState<HomePage> {
  DateTime? selected;
  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appControllerProvider);
    final now = selected ?? DateTime.now();
    final current = DateUtils.isSameDay(now, DateTime.now());
    final macros = controller.nutritionForDay(now);
    final today =
        controller
            .recordsForDay(now)
            .where(
              (r) =>
                  !r.isArchived &&
                  ![
                    RecordType.foodLibrary,
                    RecordType.savedMeal,
                    RecordType.workoutTemplate,
                    RecordType.exercise,
                  ].contains(r.type),
            )
            .toList()
          ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    final tasks = today.where((item) => item.type == RecordType.task).toList()
      ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    final water = today
        .where((r) => r.type == RecordType.water)
        .fold<double>(0, (sum, r) => sum + (r.value ?? 0));
    final calories = macros.calories;
    final spent = today
        .where(
          (item) =>
              item.type == RecordType.transaction &&
              item.details['choice'] == 'Expense',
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
          title: current ? greeting : "Day review",
          subtitle: DateFormat('EEEE, d MMMM yyyy').format(now),
          action: !current
              ? TextButton(
                  onPressed: () => setState(() => selected = null),
                  child: const Text('Today'),
                )
              : FilledButton.icon(
                  onPressed: () => showQuickAdd(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Quick add'),
                ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            IconButton(
              tooltip: 'Previous day',
              onPressed: () =>
                  setState(() => selected = DateUtils.addDaysToDate(now, -1)),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: TextButton.icon(
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(DateFormat('EEE, d MMM').format(now)),
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: now,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (mounted && date != null) setState(() => selected = date);
                },
              ),
            ),
            IconButton(
              tooltip: 'Next day',
              onPressed: current
                  ? null
                  : () => setState(
                      () => selected = DateUtils.addDaysToDate(now, 1),
                    ),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            if (current)
              for (final ml in [250, 500])
                ActionChip(
                  avatar: const Icon(Icons.water_drop_outlined),
                  label: Text('+$ml ml'),
                  onPressed: () async {
                    final entry = controller.draft(
                      type: RecordType.water,
                      title: 'Water',
                      value: ml.toDouble(),
                      unit: 'ml',
                    );
                    await controller.save(entry);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text('Added $ml ml'),
                            action: SnackBarAction(
                              label: 'Undo',
                              onPressed: () => controller.delete(entry),
                            ),
                          ),
                        );
                    }
                  },
                ),
            for (final type in [
              RecordType.food,
              RecordType.transaction,
              RecordType.journal,
            ])
              ActionChip(
                avatar: Icon(typeIcon(type)),
                label: Text(typeLabel(type)),
                onPressed: () => showRecordEditor(context, type, day: now),
              ),
          ],
        ),
        const SizedBox(height: 16),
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
              mainAxisExtent: 166,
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
                  detail: current ? 'Today' : 'Logged',
                  color: Colors.indigo,
                ),
                MetricCard(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Spending',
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
          title: 'Nutrition',
          child: Wrap(
            spacing: 18,
            runSpacing: 8,
            children: [
              for (final item in [
                ('Protein', macros.protein, controller.settings.proteinTarget),
                ('Carbs', macros.carbs, controller.settings.carbsTarget),
                ('Fat', macros.fat, controller.settings.fatTarget),
              ])
                Text(
                  '${item.$1}  ${item.$2.toStringAsFixed(1)} / ${item.$3} g',
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title:
              'Tasks · ${tasks.where((t) => t.isDone).length}/${tasks.length}',
          trailing: IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add reminder',
            onPressed: () =>
                showRecordEditor(context, RecordType.task, day: now),
          ),
          child: tasks.isEmpty
              ? EmptyState(
                  icon: Icons.task_alt_rounded,
                  title: 'A clear day',
                  message: 'Add a reminder or task when something needs your attention.',
                  action: OutlinedButton.icon(
                    onPressed: () =>
                        showRecordEditor(context, RecordType.task, day: now),
                    icon: const Icon(Icons.add),
                    label: const Text('Add reminder'),
                  ),
                )
              : Column(
                  children: tasks
                      .map((item) => RecordTile(record: item))
                      .toList(),
                ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Day timeline',
          child: today.where((item) => item.type != RecordType.task).isEmpty
              ? const EmptyState(
                  icon: Icons.history_rounded,
                  title: 'Nothing logged yet',
                  message: 'Use Quick add to log water, food, spending, sleep, or anything else.',
                )
              : Column(
                  children: today
                      .where((item) => item.type != RecordType.task)
                      .map((item) => RecordTile(record: item, showType: true))
                      .toList(),
                ),
        ),
      ],
    );
  }
}
