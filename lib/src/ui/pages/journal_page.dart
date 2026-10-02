import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/life_record.dart';
import '../../state/app_controller.dart';
import '../common.dart';
import '../record_editor.dart';

class JournalPage extends ConsumerWidget {
  const JournalPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(appControllerProvider);
    final entries = c.byType(RecordType.journal);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        PageHeader(
          title: 'Journal',
          subtitle: 'Daily reflections beside the facts you already logged',
          action: FilledButton.icon(
            onPressed: () => showRecordEditor(context, RecordType.journal),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Write'),
          ),
        ),
        const SizedBox(height: 18),
        if (entries.isEmpty)
          EmptyState(
            icon: Icons.menu_book_outlined,
            title: 'Start today’s page',
            message: 'Record your mood, energy, highlights and free-text reflection. Related health and money data stays linked by date.',
            action: FilledButton.icon(
              onPressed: () => showRecordEditor(context, RecordType.journal),
              icon: const Icon(Icons.edit),
              label: const Text('Write first entry'),
            ),
          )
        else
          ...entries.map((entry) {
            final related = c
                .recordsForDay(entry.occurredAt)
                .where((r) => r.id != entry.id)
                .toList();
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => showRecordEditor(
                    context,
                    RecordType.journal,
                    initial: entry,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    DateFormat('EEEE, d MMMM yyyy')
                                        .format(entry.occurredAt),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${entry.details['choice'] ?? 'Neutral'} mood  •  Energy ${entry.details['secondary']?.toString().isEmpty == false ? entry.details['secondary'] : '—'}/10',
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                        if (entry.note.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 14),
                          Text(
                            entry.note,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if ((entry.details['third']?.toString() ?? '')
                            .isNotEmpty) ...<Widget>[
                          const SizedBox(height: 10),
                          Text(
                            'Highlight: ${entry.details['third']}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                        if (related.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 7,
                            runSpacing: 7,
                            children: related
                                .take(7)
                                .map(
                                  (r) => Chip(
                                    avatar: Icon(typeIcon(r.type), size: 16),
                                    label: Text(
                                      '${typeLabel(r.type)}${r.value == null ? '' : ' ${r.value!.toStringAsFixed(0)}${r.unit ?? ''}'}',
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
