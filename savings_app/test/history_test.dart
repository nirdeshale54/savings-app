import 'package:app/data/store.dart';
import 'package:app/main.dart';
import 'package:app/models.dart';
import 'package:app/state/savings_controller.dart';
import 'package:app/ui/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<SavingsController> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = SavingsController(MemoryStore(), now: () => DateTime(2026, 12, 24));
    await c.load();
    await tester.pumpWidget(MaterialApp(theme: appTheme(), home: Home(c)));
    return c;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('empty history says so', (tester) async {
    await open(tester);
    await tap(tester, find.text('History'));
    expect(find.text('No savings yet'), findsOneWidget);
  });

  testWidgets('entries are listed newest first', (tester) async {
    final c = await open(tester);
    await c.addSaving(10, DateTime(2026, 12, 1));
    await c.addSaving(20, DateTime(2026, 12, 24));
    await tap(tester, find.text('History'));
    expect(tester.getTopLeft(find.text('Rs 20')).dy, lessThan(tester.getTopLeft(find.text('Rs 10')).dy));
  });

  testWidgets('delete asks first', (tester) async {
    final c = await open(tester);
    await c.addSaving(10, c.today);
    await tap(tester, find.text('History'));
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.text('Cancel'));
    expect(c.entries.length, 1);
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(c.entries, isEmpty);
    expect(find.text('No savings yet'), findsOneWidget);
  });

  testWidgets('deleting a box entry unticks the box', (tester) async {
    final c = await open(tester);
    await tap(tester, find.text('Box chart'));
    await tap(tester, find.byKey(const Key('box-2')));
    expect(c.isTicked(Period.daily, 2), true);
    await tap(tester, find.text('History'));
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(c.isTicked(Period.daily, 2), false);
  });
}
