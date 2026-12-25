import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/life_record.dart';
import '../../state/app_controller.dart';
import '../common.dart';

class InsightsPage extends ConsumerStatefulWidget {
  const InsightsPage({super.key});
  @override
  ConsumerState<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends ConsumerState<InsightsPage> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final c = ref.watch(appControllerProvider);
    final end = DateTime.now();
    final start = DateTime(end.year, end.month, end.day - _days + 1);
    final range =
        c.records
            .where(
              (r) =>
                  !r.isArchived &&
                  !r.occurredAt.isAfter(end) &&
                  !r.occurredAt.isBefore(
                    DateTime(start.year, start.month, start.day),
                  ),
            )
            .toList()
          ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    final weights = range
        .where((r) => r.type == RecordType.weight && r.value != null)
        .toList();
    final sleep = range
        .where((r) => r.type == RecordType.sleep && r.value != null)
        .toList();
    final water =
        range
            .where((r) => r.type == RecordType.water)
            .fold<double>(0, (s, r) => s + (r.value ?? 0)) /
        _days;
    final food =
        range
            .where((r) => r.type == RecordType.food)
            .fold<double>(0, (s, r) => s + (r.value ?? 0)) /
        _days;
    final workouts = range.where((r) => r.type == RecordType.workout).length;
    final expenses = range
        .where(
          (r) =>
              r.type == RecordType.transaction &&
              r.details['choice'] == 'Expense',
        )
        .fold<double>(0, (s, r) => s + (r.value ?? 0));
    final habits = range.where((r) => r.type == RecordType.habit).toList();
    final habitRate = habits.isEmpty
        ? 0.0
        : habits.where((r) => r.isDone).length / habits.length;
    final sleepAvg = sleep.isEmpty
        ? 0.0
        : sleep.fold<double>(0, (s, r) => s + r.value!) / sleep.length;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        PageHeader(
          title: 'Insights',
          subtitle: 'Your last $_days days',
          action: SegmentedButton<int>(
            segments: const <ButtonSegment<int>>[
              ButtonSegment(value: 7, label: Text('7d')),
              ButtonSegment(value: 30, label: Text('30d')),
              ButtonSegment(value: 90, label: Text('3m')),
            ],
            selected: <int>{_days},
            onSelectionChanged: (value) => setState(() => _days = value.first),
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 760 ? 4 : 2;
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 180,
              children: <Widget>[
                MetricCard(
                  icon: Icons.monitor_weight_outlined,
                  label: 'Weight change',
                  value: weights.length < 2
                      ? 'Not enough data'
                      : '${((weights.first.value ?? 0) - (weights.last.value ?? 0)).toStringAsFixed(1)} kg',
                  detail: '${weights.length} entries',
                ),
                MetricCard(
                  icon: Icons.bedtime_outlined,
                  label: 'Average sleep',
                  value: sleepAvg == 0
                      ? 'Not logged'
                      : '${sleepAvg.toStringAsFixed(1)} h',
                  color: Colors.indigo,
                ),
                MetricCard(
                  icon: Icons.fitness_center_rounded,
                  label: 'Workouts',
                  value: '$workouts',
                  detail: 'in $_days days',
                  color: Colors.red,
                ),
                MetricCard(
                  icon: Icons.repeat_rounded,
                  label: 'Habit completion',
                  value: habits.isEmpty
                      ? 'No records'
                      : '${(habitRate * 100).toStringAsFixed(0)}%',
                  progress: habits.isEmpty ? null : habitRate,
                ),
                MetricCard(
                  icon: Icons.water_drop_outlined,
                  label: 'Daily water average',
                  value: '${water.toStringAsFixed(0)} ml',
                  color: Colors.blue,
                ),
                MetricCard(
                  icon: Icons.restaurant_outlined,
                  label: 'Daily calorie average',
                  value: '${food.toStringAsFixed(0)} kcal',
                  color: Colors.orange,
                ),
                MetricCard(
                  icon: Icons.payments_outlined,
                  label: 'Spending',
                  value:
                      '${c.settings.currency} ${expenses.toStringAsFixed(0)}',
                  detail: 'in $_days days',
                  color: Colors.teal,
                ),
                MetricCard(
                  icon: Icons.dataset_outlined,
                  label: 'Total records',
                  value: '${range.length}',
                  detail: 'in this range',
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Daily logging activity',
          child: SizedBox(
            height: 260,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 22, 24, 12),
              child: BarChart(
                BarChartData(
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Theme.of(context).colorScheme.outlineVariant
                          .withValues(alpha: .4),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: const FlTitlesData(
                    topTitles: AxisTitles(),
                    rightTitles: AxisTitles(),
                    bottomTitles: AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                      ),
                    ),
                  ),
                  barGroups: List<BarChartGroupData>.generate(_days, (index) {
                    final day = DateTime(
                      start.year,
                      start.month,
                      start.day + index,
                    );
                    final count = range
                        .where((r) => DateUtils.isSameDay(r.occurredAt, day))
                        .length;
                    return BarChartGroupData(
                      x: index,
                      barRods: <BarChartRodData>[
                        BarChartRodData(
                          toY: count.toDouble(),
                          width: _days > 30
                              ? 1.5
                              : _days > 14
                              ? 4
                              : 14,
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
