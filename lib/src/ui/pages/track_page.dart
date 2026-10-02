import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/life_record.dart';
import '../../state/app_controller.dart';
import '../common.dart';
import '../record_editor.dart';

class TrackPage extends ConsumerWidget {
  const TrackPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 9,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const PageHeader(
              title: 'Track',
              subtitle: 'Health, routines and anything you want to measure',
            ),
            const SizedBox(height: 18),
            const TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: <Widget>[
                Tab(text: 'Overview'),
                Tab(text: 'Body'),
                Tab(text: 'Gym'),
                Tab(text: 'Nutrition'),
                Tab(text: 'Sleep'),
                Tab(text: 'Water'),
                Tab(text: 'Habits'),
                Tab(text: 'Routines'),
                Tab(text: 'Custom'),
              ],
            ),
            const SizedBox(height: 12),
            const Expanded(
              child: TabBarView(
                children: <Widget>[
                  _TrackOverview(),
                  _BodyTab(),
                  _GymTab(),
                  _NutritionTab(),
                  _SimpleTrackTab(
                    type: RecordType.sleep,
                    title: 'Sleep history',
                    emptyMessage:
                        'Log bedtime, wake time, duration and sleep quality.',
                  ),
                  _WaterTab(),
                  _SimpleTrackTab(
                    type: RecordType.habit,
                    title: 'Habits',
                    emptyMessage: 'Create yes/no, quantity, or duration habits with flexible schedules.',
                  ),
                  _SimpleTrackTab(
                    type: RecordType.routine,
                    title: 'Routines',
                    emptyMessage: 'Build reusable morning, evening, or custom ordered checklists.',
                  ),
                  _CustomTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackOverview extends ConsumerWidget {
  const _TrackOverview();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(appControllerProvider);
    final now = DateTime.now();
    final water = c.totalForDay(RecordType.water, now);
    final calories = c.totalForDay(RecordType.food, now);
    final latestWeight = c.byType(RecordType.weight).firstOrNull;
    final latestSleep = c.byType(RecordType.sleep).firstOrNull;
    final recent = c.records
        .where(
          (r) => <String>[
            RecordType.weight,
            RecordType.workout,
            RecordType.food,
            RecordType.sleep,
            RecordType.water,
            RecordType.habit,
            RecordType.routine,
            RecordType.customEntry,
          ].contains(r.type),
        )
        .take(10)
        .toList();
    return ListView(
      children: <Widget>[
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 760 ? 4 : 2;
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: columns == 4 ? 1.45 : 1.25,
              children: <Widget>[
                MetricCard(
                  icon: Icons.monitor_weight_outlined,
                  label: 'Latest weight',
                  value: latestWeight == null
                      ? '—'
                      : '${latestWeight.value?.toStringAsFixed(1)} kg',
                  detail: latestWeight == null ? 'Add entry' : 'Most recent',
                ),
                MetricCard(
                  icon: Icons.bedtime_outlined,
                  label: 'Last sleep',
                  value: latestSleep == null
                      ? '—'
                      : '${latestSleep.value?.toStringAsFixed(1)} h',
                  detail: latestSleep?.details['choice']?.toString(),
                  color: Colors.indigo,
                ),
                MetricCard(
                  icon: Icons.water_drop_outlined,
                  label: 'Water today',
                  value: '${water.toStringAsFixed(0)} ml',
                  progress: water / c.settings.waterTargetMl,
                  color: Colors.blue,
                ),
                MetricCard(
                  icon: Icons.restaurant_outlined,
                  label: 'Calories today',
                  value: '${calories.toStringAsFixed(0)} kcal',
                  progress: calories / c.settings.calorieTarget,
                  color: Colors.orange,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Recent activity',
          child: recent.isEmpty
              ? const EmptyState(
                  icon: Icons.timeline_rounded,
                  title: 'Your history starts here',
                  message: 'Choose a tracker above or use Quick add to log your first entry.',
                )
              : Column(
                  children: recent
                      .map((r) => RecordTile(record: r, showType: true))
                      .toList(),
                ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _BodyTab extends ConsumerWidget {
  const _BodyTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref
        .watch(appControllerProvider)
        .byType(RecordType.weight)
        .reversed
        .toList();
    return ListView(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Weight & body',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => showRecordEditor(context, RecordType.body),
              icon: const Icon(Icons.straighten),
              label: const Text('Measurement'),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => showRecordEditor(context, RecordType.weight),
              icon: const Icon(Icons.add),
              label: const Text('Weight'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (records.length >= 2)
          Card(
            child: SizedBox(
              height: 240,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 24, 24, 12),
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: const FlTitlesData(
                      topTitles: AxisTitles(),
                      rightTitles: AxisTitles(),
                      bottomTitles: AxisTitles(),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 38,
                        ),
                      ),
                    ),
                    lineBarsData: <LineChartBarData>[
                      LineChartBarData(
                        spots: records
                            .asMap()
                            .entries
                            .map(
                              (e) =>
                                  FlSpot(e.key.toDouble(), e.value.value ?? 0),
                            )
                            .toList(),
                        isCurved: true,
                        barWidth: 3,
                        color: Theme.of(context).colorScheme.primary,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Theme.of(context).colorScheme.primary
                              .withValues(alpha: .08),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (records.length >= 2) const SizedBox(height: 12),
        _RecordList(
          records: records.reversed.toList(),
          type: RecordType.weight,
          message: 'Log weight and optional body measurements. Trends appear after two entries.',
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _GymTab extends ConsumerWidget {
  const _GymTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(appControllerProvider);
    final workouts = c.byType(RecordType.workout);
    return ListView(
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            FilledButton.icon(
              onPressed: () => showRecordEditor(context, RecordType.workout),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start workout'),
            ),
            OutlinedButton.icon(
              onPressed: () =>
                  showRecordEditor(context, RecordType.workoutTemplate),
              icon: const Icon(Icons.content_copy_rounded),
              label: const Text('Template'),
            ),
            OutlinedButton.icon(
              onPressed: () => showRecordEditor(context, RecordType.exercise),
              icon: const Icon(Icons.add),
              label: const Text('Exercise'),
            ),
            if (workouts.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () {
                  final last = workouts.first;
                  showRecordEditor(
                    context,
                    RecordType.workout,
                    initial: c.draft(
                      type: RecordType.workout,
                      title: last.title,
                      value: last.value,
                      unit: last.unit,
                      details: last.details,
                      note: last.note,
                    ),
                  );
                },
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Repeat last'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _RecordList(
          records: workouts,
          type: RecordType.workout,
          message: 'Log sets, weight, reps, RPE, duration and total volume. Previous sessions stay visible here.',
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _NutritionTab extends ConsumerWidget {
  const _NutritionTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(appControllerProvider);
    final now = DateTime.now();
    final calories = c.totalForDay(RecordType.food, now);
    final protein = c.detailTotalForDay(RecordType.food, 'secondary', now);
    final carbs = c.detailTotalForDay(RecordType.food, 'third', now);
    final fat = c.detailTotalForDay(RecordType.food, 'fourth', now);
    return ListView(
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            FilledButton.icon(
              onPressed: () => showRecordEditor(context, RecordType.food),
              icon: const Icon(Icons.add),
              label: const Text('Log food'),
            ),
            OutlinedButton.icon(
              onPressed: () =>
                  showRecordEditor(context, RecordType.foodLibrary),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Save food'),
            ),
            OutlinedButton.icon(
              onPressed: () => showRecordEditor(context, RecordType.savedMeal),
              icon: const Icon(Icons.restaurant_menu_rounded),
              label: const Text('Meal template'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Today’s nutrition',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                _ProgressLine(
                  label: 'Calories',
                  value: calories,
                  target: c.settings.calorieTarget.toDouble(),
                  unit: 'kcal',
                  color: Colors.orange,
                ),
                _ProgressLine(
                  label: 'Protein',
                  value: protein,
                  target: c.settings.proteinTarget.toDouble(),
                  unit: 'g',
                  color: Colors.red,
                ),
                _ProgressLine(
                  label: 'Carbs',
                  value: carbs,
                  target: c.settings.carbsTarget.toDouble(),
                  unit: 'g',
                  color: Colors.amber.shade700,
                ),
                _ProgressLine(
                  label: 'Fat',
                  value: fat,
                  target: c.settings.fatTarget.toDouble(),
                  unit: 'g',
                  color: Colors.blueGrey,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _RecordList(
          records: c.byType(RecordType.food),
          type: RecordType.food,
          message:
              'Log a food or reusable meal to see calories and macros here.',
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({
    required this.label,
    required this.value,
    required this.target,
    required this.unit,
    required this.color,
  });
  final String label;
  final double value;
  final double target;
  final String unit;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(label)),
            Text(
              '${value.toStringAsFixed(0)} / ${target.toStringAsFixed(0)} $unit',
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: (value / target).clamp(0, 1),
          minHeight: 7,
          borderRadius: BorderRadius.circular(8),
          color: color,
        ),
      ],
    ),
  );
}

class _WaterTab extends ConsumerWidget {
  const _WaterTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(appControllerProvider);
    final amount = c.totalForDay(RecordType.water, DateTime.now());
    Future<void> add(double ml) => c.save(
      c.draft(type: RecordType.water, title: 'Water', value: ml, unit: 'ml'),
    );
    return ListView(
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: <Widget>[
                Icon(
                  Icons.water_drop_rounded,
                  size: 46,
                  color: Colors.blue.shade500,
                ),
                const SizedBox(height: 8),
                Text(
                  '${amount.toStringAsFixed(0)} / ${c.settings.waterTargetMl} ml',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (amount / c.settings.waterTargetMl).clamp(0, 1),
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.blue,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: <Widget>[
                    ActionChip(
                      label: const Text('+250 ml'),
                      onPressed: () => add(250),
                    ),
                    ActionChip(
                      label: const Text('+500 ml'),
                      onPressed: () => add(500),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.edit, size: 16),
                      label: const Text('Custom'),
                      onPressed: () =>
                          showRecordEditor(context, RecordType.water),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _RecordList(
          records: c.byType(RecordType.water),
          type: RecordType.water,
          message: 'Use a preset above for one-tap logging.',
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _SimpleTrackTab extends ConsumerWidget {
  const _SimpleTrackTab({
    required this.type,
    required this.title,
    required this.emptyMessage,
  });
  final String type;
  final String title;
  final String emptyMessage;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(appControllerProvider).byType(type);
    return ListView(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            FilledButton.icon(
              onPressed: () => showRecordEditor(context, type),
              icon: const Icon(Icons.add),
              label: Text('Add ${typeLabel(type).toLowerCase()}'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _RecordList(records: records, type: type, message: emptyMessage),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _CustomTab extends ConsumerWidget {
  const _CustomTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(appControllerProvider);
    return ListView(
      children: <Widget>[
        Wrap(
          spacing: 8,
          children: <Widget>[
            FilledButton.icon(
              onPressed: () =>
                  showRecordEditor(context, RecordType.customEntry),
              icon: const Icon(Icons.add_chart),
              label: const Text('Log entry'),
            ),
            OutlinedButton.icon(
              onPressed: () =>
                  showRecordEditor(context, RecordType.customTracker),
              icon: const Icon(Icons.tune),
              label: const Text('Create tracker'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Trackers',
          child: c.byType(RecordType.customTracker).isEmpty
              ? const EmptyState(
                  icon: Icons.tune_rounded,
                  title: 'Make tracking fit your life',
                  message: 'Create number, duration, yes/no, rating, or text trackers with optional targets and reminders.',
                )
              : Column(
                  children: c
                      .byType(RecordType.customTracker)
                      .map((r) => RecordTile(record: r))
                      .toList(),
                ),
        ),
        const SizedBox(height: 12),
        _RecordList(
          records: c.byType(RecordType.customEntry),
          type: RecordType.customEntry,
          message: 'Tracker entries and their history appear here.',
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _RecordList extends StatelessWidget {
  const _RecordList({
    required this.records,
    required this.type,
    required this.message,
  });
  final List<LifeRecord> records;
  final String type;
  final String message;
  @override
  Widget build(BuildContext context) => Card(
    child: records.isEmpty
        ? EmptyState(
            icon: typeIcon(type),
            title: 'No ${typeLabel(type).toLowerCase()} entries yet',
            message: message,
            action: FilledButton.icon(
              onPressed: () => showRecordEditor(context, type),
              icon: const Icon(Icons.add),
              label: const Text('Add entry'),
            ),
          )
        : Column(children: records.map((r) => RecordTile(record: r)).toList()),
  );
}
