import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/life_record.dart';
import '../../state/app_controller.dart';
import '../common.dart';
import '../record_editor.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});
  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  String _query = '';
  String? _type;
  @override
  Widget build(BuildContext context) {
    final results = ref
        .watch(appControllerProvider)
        .search(_query, type: _type);
    return Scaffold(
      appBar: AppBar(title: const Text('Search DailyDashboard')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: <Widget>[
            SearchBar(
              autoFocus: true,
              leading: const Icon(Icons.search),
              hintText: 'Notes, tasks, journal, food, workouts, money…',
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: <Widget>[
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _type == null,
                    onSelected: (_) => setState(() => _type = null),
                  ),
                  const SizedBox(width: 7),
                  ...<String>[
                    RecordType.note,
                    RecordType.task,
                    RecordType.journal,
                    RecordType.food,
                    RecordType.workout,
                    RecordType.transaction,
                    RecordType.customEntry,
                  ].expand(
                    (type) => <Widget>[
                      ChoiceChip(
                        label: Text(typeLabel(type)),
                        selected: _type == type,
                        onSelected: (_) => setState(() => _type = type),
                      ),
                      const SizedBox(width: 7),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _query.isEmpty
                  ? const EmptyState(
                      icon: Icons.search_rounded,
                      title: 'Find anything quickly',
                      message: 'Search across notes, reminders, journal, foods, workouts, transactions and custom entries.',
                    )
                  : results.isEmpty
                  ? const EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matches',
                      message:
                          'Try a shorter phrase or choose a different filter.',
                    )
                  : Card(
                      child: ListView.separated(
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, index) =>
                            RecordTile(record: results[index], showType: true),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
