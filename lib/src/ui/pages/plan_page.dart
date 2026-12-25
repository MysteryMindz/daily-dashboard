import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/life_record.dart';
import '../../state/app_controller.dart';
import '../common.dart';
import '../record_editor.dart';

class PlanPage extends ConsumerStatefulWidget {
  const PlanPage({super.key});
  @override
  ConsumerState<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends ConsumerState<PlanPage> {
  String _filter = 'Today';

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appControllerProvider);
    final now = DateTime.now();
    final allTasks = controller.byType(RecordType.task);
    final alarms = controller.byType(RecordType.alarm);
    final tasks = switch (_filter) {
      'Overdue' =>
        allTasks
            .where(
              (t) =>
                  !t.isDone && t.occurredAt.isBefore(DateUtils.dateOnly(now)),
            )
            .toList(),
      'Today' =>
        allTasks
            .where((t) => _sameDay(t.occurredAt, now) && !t.isDone)
            .toList(),
      'Upcoming' =>
        allTasks
            .where(
              (t) =>
                  !t.occurredAt.isBefore(
                    DateTime(now.year, now.month, now.day + 1),
                  ) &&
                  !t.isDone,
            )
            .toList(),
      'Completed' => allTasks.where((t) => t.isDone).toList(),
      _ => allTasks,
    };
    if (_filter != 'Completed') {
      tasks.sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          PageHeader(
            title: 'Plan',
            subtitle: 'Tasks, reminders and alarms',
            action: FilledButton.icon(
              onPressed: () => showRecordEditor(
                context,
                _filter == "Alarms" ? RecordType.alarm : RecordType.task,
              ),
              icon: const Icon(Icons.add),
              label: Text(_filter == 'Alarms' ? 'Alarm' : 'Reminder'),
            ),
          ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<String>(
              segments: const <ButtonSegment<String>>[
                ButtonSegment(
                  value: 'Today',
                  label: Text('Today'),
                  icon: Icon(Icons.today_outlined),
                ),
                ButtonSegment(
                  value: 'Overdue',
                  label: Text('Overdue'),
                  icon: Icon(Icons.history),
                ),
                ButtonSegment(
                  value: 'Upcoming',
                  label: Text('Upcoming'),
                  icon: Icon(Icons.upcoming_outlined),
                ),
                ButtonSegment(
                  value: 'Completed',
                  label: Text('Completed'),
                  icon: Icon(Icons.done_all_rounded),
                ),
                ButtonSegment(
                  value: 'Alarms',
                  label: Text('Alarms'),
                  icon: Icon(Icons.alarm_outlined),
                ),
              ],
              selected: <String>{_filter},
              onSelectionChanged: (value) =>
                  setState(() => _filter = value.first),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Card(
              child: _filter == 'Alarms'
                  ? alarms.isEmpty
                        ? EmptyState(
                            icon: Icons.alarm_off_outlined,
                            title: 'No alarms',
                            message: 'Schedule an alarm-like local alert. Exact delivery depends on the operating system.',
                            action: FilledButton.icon(
                              onPressed: () =>
                                  showRecordEditor(context, RecordType.alarm),
                              icon: const Icon(Icons.add_alarm),
                              label: const Text('Add alarm'),
                            ),
                          )
                        : ListView.separated(
                            itemCount: alarms.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (_, index) =>
                                RecordTile(record: alarms[index]),
                          )
                  : tasks.isEmpty
                  ? EmptyState(
                      icon: Icons.event_available_outlined,
                      title: 'Nothing here',
                      message: _filter == 'Today'
                          ? 'Your open tasks for today will appear here.'
                          : 'Tasks matching this view will appear here.',
                    )
                  : ListView.separated(
                      itemCount: tasks.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, index) =>
                          RecordTile(record: tasks[index]),
                    ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
