import 'package:daily_dashboard/src/ui/pages/home_page.dart';
import 'package:daily_dashboard/src/ui/pages/plan_page.dart';
import 'package:daily_dashboard/src/ui/pages/search_page.dart';
import 'package:daily_dashboard/src/models/life_record.dart';
import 'package:daily_dashboard/src/services/notification_service.dart';
import 'package:daily_dashboard/src/state/app_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:daily_dashboard/src/access.dart';
import 'package:daily_dashboard/src/data/local_store.dart';
import 'package:daily_dashboard/src/ui/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('day review navigates back and returns to today', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(screen(const HomePage()));
    await tester.tap(find.byTooltip('Previous day'));
    await tester.pumpAndSettle();
    expect(find.text('Day review'), findsOneWidget);
    await tester.tap(find.text('Today').first);
    await tester.pumpAndSettle();
    expect(find.text('+250 ml'), findsOneWidget);
  });
  testWidgets('overdue has yesterday and upcoming includes midnight', (
    tester,
  ) async {
    await tester.pumpWidget(screen(const PlanPage()));
    await tester.tap(find.text('Overdue'));
    await tester.pumpAndSettle();
    expect(find.text('Late'), findsOneWidget);
    await tester.tap(find.text('Upcoming'));
    await tester.pumpAndSettle();
    expect(find.text('Midnight'), findsOneWidget);
  });
  testWidgets('search browses tasks without typing', (tester) async {
    await tester.pumpWidget(screen(const SearchPage()));
    await tester.tap(find.byType(ChoiceChip).at(1));
    await tester.pumpAndSettle();
    expect(find.text('Late'), findsOneWidget);
  });

  testWidgets('personal mode opens without cloud or seller approval', (
    tester,
  ) async {
    await tester.pumpWidget(
      AccessGate(
        local: () => const MaterialApp(home: Text('Offline workspace')),
        builder: (_, id) => const Text('Cloud'),
      ),
    );
    expect(find.text('Offline workspace'), findsOneWidget);
  });

  test('account caches never reuse the personal database', () {
    final first = LocalStore(owner: 'alice').databaseName;
    expect(first, isNot(LocalStore(owner: 'bob').databaseName));
    expect(first, isNot(LocalStore().databaseName));
  });
  testWidgets('missing cloud config keeps private workspace closed', (
    tester,
  ) async {
    await tester.pumpWidget(
      AccessGate(builder: (_, id) => const Text('Private records')),
    );
    await tester.pump();
    expect(find.textContaining('Account service unavailable'), findsOneWidget);
    expect(find.text('Private records'), findsNothing);
  });
  testWidgets('page headers expose clear title and subtitle', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PageHeader(title: 'Today', subtitle: 'Friday, 2 October'),
        ),
      ),
    );

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Friday, 2 October'), findsOneWidget);
  });
}

Widget screen(Widget page) => ProviderScope(
  overrides: [appControllerProvider.overrideWith((ref) => Fixture())],
  child: MaterialApp(home: Scaffold(body: page)),
);

class Fixture extends AppController {
  Fixture() : super(LocalStore(), NotificationService());
  @override
  List<LifeRecord> byType(String type, {bool includeArchived = false}) =>
      type != RecordType.task
      ? []
      : [
          for (final n in [-1, 1])
            draft(
              type: type,
              title: n < 0 ? 'Late' : 'Midnight',
              occurredAt: DateUtils.addDaysToDate(DateTime.now(), n),
            ),
        ];
  @override
  List<LifeRecord> search(String query, {String? type}) => byType(type ?? '');
}
