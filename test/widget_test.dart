import 'package:daily_dashboard/src/ui/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
