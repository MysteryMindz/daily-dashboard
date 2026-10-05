import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pages/calendar_page.dart';
import 'pages/home_page.dart';
import 'pages/insights_page.dart';
import 'pages/journal_page.dart';
import 'pages/money_page.dart';
import 'pages/more_page.dart';
import 'pages/notes_page.dart';
import 'pages/plan_page.dart';
import 'pages/search_page.dart';
import 'pages/settings_page.dart';
import 'pages/track_page.dart';
import 'record_editor.dart';

class QuickAddIntent extends Intent {
  const QuickAddIntent();
}

class DailyDashboardShell extends StatefulWidget {
  const DailyDashboardShell({super.key, required this.cloudReady});
  final bool cloudReady;
  @override
  State<DailyDashboardShell> createState() => _DailyDashboardShellState();
}

class _DailyDashboardShellState extends State<DailyDashboardShell> {
  int _selected = 0;

  List<Widget> get _pages => <Widget>[
    const HomePage(),
    const PlanPage(),
    const CalendarPage(),
    const TrackPage(),
    const MoneyPage(),
    const NotesPage(),
    const JournalPage(),
    const InsightsPage(),
    SettingsPage(cloudReady: widget.cloudReady),
    MorePage(onOpen: (index) => setState(() => _selected = index)),
  ];

  static const _desktopDestinations = <({String label, IconData icon})>[
    (label: 'Today', icon: Icons.today_outlined),
    (label: 'Plan', icon: Icons.task_alt_outlined),
    (label: 'Calendar', icon: Icons.calendar_month_outlined),
    (label: 'Track', icon: Icons.monitor_heart_outlined),
    (label: 'Money', icon: Icons.account_balance_wallet_outlined),
    (label: 'Notes', icon: Icons.sticky_note_2_outlined),
    (label: 'Journal', icon: Icons.menu_book_outlined),
    (label: 'Insights', icon: Icons.insights_outlined),
    (label: 'Settings', icon: Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.keyN, control: true):
            QuickAddIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          QuickAddIntent: CallbackAction<QuickAddIntent>(
            onInvoke: (_) {
              showQuickAdd(context);
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            body: SafeArea(
              child: Row(
                children: <Widget>[
                  if (desktop) _sidebar(),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        _topBar(desktop),
                        Expanded(
                          child: IndexedStack(
                            index: _selected,
                            children: _pages,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: desktop
                ? null
                : NavigationBar(
                    selectedIndex: _mobileIndex,
                    onDestinationSelected: (index) {
                      if (index == 2) {
                        showQuickAdd(context);
                        return;
                      }
                      setState(
                        () => _selected = switch (index) {
                          0 => 0,
                          1 => 1,
                          3 => 3,
                          _ => 9,
                        },
                      );
                    },
                    destinations: const <NavigationDestination>[
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.task_alt_outlined),
                        selectedIcon: Icon(Icons.task_alt_rounded),
                        label: 'Plan',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.add_circle_outline),
                        selectedIcon: Icon(Icons.add_circle),
                        label: 'Add',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.monitor_heart_outlined),
                        selectedIcon: Icon(Icons.monitor_heart_rounded),
                        label: 'Track',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.grid_view_outlined),
                        selectedIcon: Icon(Icons.grid_view_rounded),
                        label: 'More',
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  int get _mobileIndex => switch (_selected) {
    0 => 0,
    1 || 2 => 1,
    3 => 3,
    _ => 4,
  };

  Widget _topBar(bool desktop) => Container(
    height: 64,
    padding: EdgeInsets.symmetric(horizontal: desktop ? 20 : 12),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant
              .withValues(alpha: .55),
        ),
      ),
    ),
    child: Row(
      children: <Widget>[
        if (!desktop) ...<Widget>[
          Icon(
            Icons.auto_stories_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            'DailyDashboard',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
        if (desktop)
          Text(
            _selected < _desktopDestinations.length
                ? _desktopDestinations[_selected].label
                : 'DailyDashboard',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        const Spacer(),
        if (desktop)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Chip(
              avatar: Icon(
                widget.cloudReady
                    ? Icons.cloud_done_outlined
                    : Icons.cloud_off_outlined,
                size: 16,
              ),
              label: Text(widget.cloudReady ? 'Cloud ready' : 'Local only'),
            ),
          ),
        IconButton(
          tooltip: 'Search',
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const SearchPage())),
          icon: const Icon(Icons.search_rounded),
        ),
      ],
    ),
  );

  Widget _sidebar() => Container(
    width: 230,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border(
        right: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant
              .withValues(alpha: .55),
        ),
      ),
    ),
    child: Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 16, 18),
          child: Row(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(9),
                  child: Icon(Icons.auto_stories_rounded, color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'DailyDashboard',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Your day, remembered',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            children: _desktopDestinations.asMap().entries.map((entry) {
              final active = _selected == entry.key;
              return Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    selected: active,
                    selectedTileColor: Theme.of(context)
                        .colorScheme
                        .secondaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    leading: Icon(entry.value.icon),
                    title: Text(entry.value.label),
                    onTap: () => setState(() => _selected = entry.key),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
            ),
            onPressed: () => showQuickAdd(context),
            icon: const Icon(Icons.add),
            label: const Text('Quick add'),
          ),
        ),
      ],
    ),
  );
}
