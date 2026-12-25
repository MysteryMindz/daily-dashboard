import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/life_record.dart';
import '../state/app_controller.dart';
import 'record_editor.dart';

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
      ?action,
    ],
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 46, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (action != null) ...<Widget>[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.detail,
    this.progress,
    this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final String? detail;
  final double? progress;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(icon, color: accent, size: 20),
                  ),
                ),
                const Spacer(),
                if (detail != null)
                  Flexible(
                    child: Text(
                      detail!,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (progress != null) ...<Widget>[
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: progress!.clamp(0, 1),
                minHeight: 6,
                borderRadius: BorderRadius.circular(8),
                color: accent,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class RecordTile extends ConsumerWidget {
  const RecordTile({super.key, required this.record, this.showType = false});
  final LifeRecord record;
  final bool showType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(appControllerProvider);
    final completable =
        record.type == RecordType.task ||
        record.type == RecordType.habit ||
        record.type == RecordType.routine;
    return ListTile(
      leading: completable
          ? Checkbox(
              value: record.isDone,
              onChanged: (_) => controller.toggleDone(record),
            )
          : CircleAvatar(
              backgroundColor: typeColor(
                context,
                record.type,
              ).withValues(alpha: .12),
              child: Icon(
                typeIcon(record.type),
                size: 20,
                color: typeColor(context, record.type),
              ),
            ),
      title: Text(
        record.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          decoration: record.isDone ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Text(
        <String>[
          if (showType) typeLabel(record.type),
          DateFormat('d MMM, h:mm a').format(record.occurredAt),
          if (record.value != null)
            '${record.value!.toStringAsFixed(record.value! % 1 == 0 ? 0 : 1)} ${record.unit ?? ''}'
                .trim(),
          if (record.note.isNotEmpty) record.note,
        ].join('  •  '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => showRecordEditor(context, record.type, initial: record),
      trailing: PopupMenuButton<String>(
        onSelected: (value) async {
          if (value == 'repeat') {
            final entry = controller.draft(
              type: record.type,
              title: record.title,
              value: record.value,
              unit: record.unit,
              note: record.note,
              details: record.details,
            );
            await controller.save(entry);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Logged ${record.title}'),
                  action: SnackBarAction(
                    label: 'Undo',
                    onPressed: () => controller.delete(entry),
                  ),
                ),
              );
            }
          }
          if (value == 'tomorrow') {
            final now = DateTime.now();
            await controller.save(
              record.copyWith(
                occurredAt: DateTime(
                  now.year,
                  now.month,
                  now.day + 1,
                  record.occurredAt.hour,
                  record.occurredAt.minute,
                ),
              ),
              scheduleNotification: true,
            );
          }
          if (value == 'archive') await controller.archive(record);
          if (value == 'delete' && context.mounted) {
            final yes = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Delete this entry?'),
                content: const Text(
                  'It will be removed locally and queued for deletion during the next sync.',
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );
            if (yes == true) await controller.delete(record);
          }
        },
        itemBuilder: (_) => <PopupMenuEntry<String>>[
          if ([
            RecordType.water,
            RecordType.food,
            RecordType.workout,
            RecordType.transaction,
            RecordType.customEntry,
          ].contains(record.type))
            const PopupMenuItem(
              value: 'repeat',
              child: Text('Log again today'),
            ),
          if (record.type == RecordType.task &&
              !record.isDone &&
              !record.isArchived)
            const PopupMenuItem(
              value: 'tomorrow',
              child: Text('Move to tomorrow'),
            ),
          PopupMenuItem(
            value: 'archive',
            child: Text(record.isArchived ? 'Unarchive' : 'Archive'),
          ),
          const PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });
  final String title;
  final Widget child;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 10, 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
        child,
      ],
    ),
  );
}
