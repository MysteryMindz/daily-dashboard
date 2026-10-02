import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/life_record.dart';
import '../../state/app_controller.dart';
import '../common.dart';
import '../record_editor.dart';

class NotesPage extends ConsumerStatefulWidget {
  const NotesPage({super.key});
  @override
  ConsumerState<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends ConsumerState<NotesPage> {
  String _query = '';
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final c = ref.watch(appControllerProvider);
    final notes =
        c.byType(RecordType.note, includeArchived: _showArchived).where((n) {
          if (!_showArchived && n.isArchived) return false;
          return _query.isEmpty ||
              n.title.toLowerCase().contains(_query.toLowerCase()) ||
              n.note.toLowerCase().contains(_query.toLowerCase());
        }).toList()..sort((a, b) {
          final pinned = (b.details['flag'] == true ? 1 : 0).compareTo(
            a.details['flag'] == true ? 1 : 0,
          );
          return pinned != 0 ? pinned : b.updatedAt.compareTo(a.updatedAt);
        });
    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        PageHeader(
          title: 'Notes',
          subtitle: 'Fast notes, checklists, tags and pins',
          action: FilledButton.icon(
            onPressed: () => showRecordEditor(context, RecordType.note),
            icon: const Icon(Icons.add),
            label: const Text('Note'),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: SearchBar(
                hintText: 'Search notes and tags',
                leading: const Icon(Icons.search),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            const SizedBox(width: 8),
            FilterChip(
              label: const Text('Archived'),
              selected: _showArchived,
              onSelected: (value) => setState(() => _showArchived = value),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (notes.isEmpty)
          EmptyState(
            icon: Icons.sticky_note_2_outlined,
            title: 'Capture what matters',
            message: 'Create a plain note or checklist, add tags, choose a color, and pin the important ones.',
            action: FilledButton.icon(
              onPressed: () => showRecordEditor(context, RecordType.note),
              icon: const Icon(Icons.add),
              label: const Text('Create note'),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 1000
                  ? 4
                  : constraints.maxWidth > 650
                  ? 3
                  : constraints.maxWidth > 420
                  ? 2
                  : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: columns == 1 ? 2.2 : 1.15,
                ),
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => showRecordEditor(
                        context,
                        RecordType.note,
                        initial: note,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    note.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (note.details['flag'] == true)
                                  const Icon(Icons.push_pin_rounded, size: 18),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: Text(
                                note.note.isEmpty
                                    ? 'No additional text'
                                    : note.note,
                                maxLines: 8,
                                overflow: TextOverflow.fade,
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${note.details['secondary'] ?? ''}${(note.details['secondary'] ?? '').toString().isNotEmpty ? '  •  ' : ''}${DateFormat('d MMM').format(note.updatedAt.toLocal())}',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}
