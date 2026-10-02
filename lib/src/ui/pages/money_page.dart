import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/life_record.dart';
import '../../state/app_controller.dart';
import '../common.dart';
import '../record_editor.dart';

class MoneyPage extends ConsumerWidget {
  const MoneyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(appControllerProvider);
    final now = DateTime.now();
    final transactions = c.byType(RecordType.transaction);
    final month = transactions
        .where(
          (r) =>
              r.occurredAt.year == now.year && r.occurredAt.month == now.month,
        )
        .toList();
    final income = month
        .where((r) => r.details['choice'] == 'Income')
        .fold<double>(0, (s, r) => s + (r.value ?? 0));
    final expenses = month
        .where(
          (r) =>
              r.details['choice'] != 'Income' &&
              r.details['choice'] != 'Transfer',
        )
        .fold<double>(0, (s, r) => s + (r.value ?? 0));
    final budgets = c.byType(RecordType.budget);
    final overallBudget = budgets
        .where((b) => (b.details['secondary']?.toString() ?? '').isEmpty)
        .firstOrNull
        ?.value;
    final subscriptions = c.byType(RecordType.subscription);
    final subscriptionMonthly = subscriptions.fold<double>(0, (sum, item) {
      final frequency = item.details['choice'];
      final amount = item.value ?? 0;
      return sum +
          (frequency == 'Yearly'
              ? amount / 12
              : frequency == 'Weekly'
              ? amount * 52 / 12
              : frequency == 'Quarterly'
              ? amount / 3
              : amount);
    });
    final byCategory = <String, double>{};
    for (final item in month.where((r) => r.details['choice'] == 'Expense')) {
      final category = item.details['secondary']?.toString().trim();
      byCategory[category == null || category.isEmpty ? 'Other' : category] =
          (byCategory[category] ?? 0) + (item.value ?? 0);
    }

    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        PageHeader(
          title: 'Money',
          subtitle:
              'A private manual view of spending, budgets and recurring costs',
          action: FilledButton.icon(
            onPressed: () => showRecordEditor(context, RecordType.transaction),
            icon: const Icon(Icons.add),
            label: const Text('Transaction'),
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
              childAspectRatio: columns == 4 ? 1.5 : 1.25,
              children: <Widget>[
                MetricCard(
                  icon: Icons.south_west_rounded,
                  label: 'Income this month',
                  value: '${c.settings.currency} ${income.toStringAsFixed(0)}',
                  color: Colors.green,
                ),
                MetricCard(
                  icon: Icons.north_east_rounded,
                  label: 'Expenses this month',
                  value:
                      '${c.settings.currency} ${expenses.toStringAsFixed(0)}',
                  color: Colors.red,
                ),
                MetricCard(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Net this month',
                  value:
                      '${c.settings.currency} ${(income - expenses).toStringAsFixed(0)}',
                  detail: overallBudget == null
                      ? 'No budget set'
                      : '${(expenses / overallBudget * 100).clamp(0, 999).toStringAsFixed(0)}% of budget',
                ),
                MetricCard(
                  icon: Icons.autorenew_rounded,
                  label: 'Recurring monthly',
                  value:
                      '${c.settings.currency} ${subscriptionMonthly.toStringAsFixed(0)}',
                  detail: '${subscriptions.length} subscriptions',
                  color: Colors.deepPurple,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            OutlinedButton.icon(
              onPressed: () => showRecordEditor(context, RecordType.budget),
              icon: const Icon(Icons.donut_large_rounded),
              label: const Text('Set budget'),
            ),
            OutlinedButton.icon(
              onPressed: () =>
                  showRecordEditor(context, RecordType.subscription),
              icon: const Icon(Icons.autorenew_rounded),
              label: const Text('Add subscription'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (byCategory.isNotEmpty) ...<Widget>[
          SectionCard(
            title: 'Spending by category',
            child: SizedBox(
              height: 230,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 44,
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final keys = byCategory.keys.toList();
                            if (value.toInt() >= keys.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                keys[value.toInt()],
                                style: const TextStyle(fontSize: 10),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: byCategory.values
                        .toList()
                        .asMap()
                        .entries
                        .map(
                          (e) => BarChartGroupData(
                            x: e.key,
                            barRods: <BarChartRodData>[
                              BarChartRodData(
                                toY: e.value,
                                color: Theme.of(context).colorScheme.primary,
                                width: 20,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        SectionCard(
          title: 'Transactions',
          child: transactions.isEmpty
              ? EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No transactions yet',
                  message: 'Add expenses, income, or transfers manually. No bank connection is used.',
                  action: FilledButton.icon(
                    onPressed: () =>
                        showRecordEditor(context, RecordType.transaction),
                    icon: const Icon(Icons.add),
                    label: const Text('Add transaction'),
                  ),
                )
              : Column(
                  children: transactions
                      .map((r) => RecordTile(record: r))
                      .toList(),
                ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Budgets',
          child: budgets.isEmpty
              ? const EmptyState(
                  icon: Icons.donut_large_outlined,
                  title: 'No budgets',
                  message: 'Set an overall monthly budget or category limits.',
                )
              : Column(
                  children: budgets.map((r) => RecordTile(record: r)).toList(),
                ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Subscriptions',
          child: subscriptions.isEmpty
              ? const EmptyState(
                  icon: Icons.autorenew_rounded,
                  title: 'No recurring payments',
                  message: 'Track monthly or yearly subscriptions and their next due date.',
                )
              : Column(
                  children: subscriptions
                      .map((r) => RecordTile(record: r))
                      .toList(),
                ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
