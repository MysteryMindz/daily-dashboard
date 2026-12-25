import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/life_record.dart';
import '../../state/app_controller.dart';
import '../common.dart';
import '../record_editor.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});
  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appControllerProvider);
    final items =
        controller
            .recordsForDay(_selected)
            .where(
              (r) => r.type == RecordType.task || r.type == RecordType.alarm,
            )
            .where((r) => !r.isArchived)
            .toList()
          ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        PageHeader(
          title: 'Calendar',
          subtitle: 'Month and selected-day agenda',
          action: FilledButton.icon(
            onPressed: () =>
                showRecordEditor(context, RecordType.task, day: _selected),
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () => setState(
                        () => _month = DateTime(_month.year, _month.month - 1),
                      ),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        DateFormat('MMMM yyyy').format(_month),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(
                        () => _month = DateTime(_month.year, _month.month + 1),
                      ),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children:
                      <String>[
                            if (!controller.settings.weekStartsMonday) "Sun",
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                            if (controller.settings.weekStartsMonday) 'Sun',
                          ]
                          .map(
                            (d) => Expanded(
                              child: Text(
                                d,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          )
                          .toList(),
                ),
                const SizedBox(height: 8),
                _monthGrid(controller),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: DateFormat('EEEE, d MMMM').format(_selected),
          trailing: IconButton(
            onPressed: () =>
                showRecordEditor(context, RecordType.task, day: _selected),
            icon: const Icon(Icons.add),
          ),
          child: items.isEmpty
              ? const EmptyState(
                  icon: Icons.event_note_outlined,
                  title: 'No agenda items',
                  message: 'Tap a date or add a reminder for this day.',
                )
              : Column(
                  children: items
                      .map((item) => RecordTile(record: item))
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _monthGrid(AppController controller) {
    final firstWeekday = controller.settings.weekStartsMonday
        ? _month.weekday
        : 1 + _month.weekday % 7;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.25,
      ),
      itemCount: firstWeekday - 1 + days,
      itemBuilder: (context, index) {
        if (index < firstWeekday - 1) return const SizedBox.shrink();
        final day = index - firstWeekday + 2;
        final date = DateTime(_month.year, _month.month, day);
        final selected = DateUtils.isSameDay(date, _selected);
        final count = controller
            .recordsForDay(date)
            .where(
              (r) => r.type == RecordType.task || r.type == RecordType.alarm,
            )
            .length;
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _selected = date),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: selected
                  ? Theme.of(context).colorScheme.primaryContainer
                  : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  '$day',
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : null,
                  ),
                ),
                if (count > 0)
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
