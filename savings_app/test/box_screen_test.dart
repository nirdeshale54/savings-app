import 'package:app/data/store.dart';
import 'package:app/state/savings_controller.dart';
import 'package:app/ui/box_screen.dart';
import 'package:app/ui/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> open(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = SavingsController(MemoryStore(), now: () => DateTime(2026, 12, 24));
    await c.load();
    await tester.pumpWidget(MaterialApp(
      theme: appTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(body: BoxScreen(c)),
    ));
  }

  String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  bool baseEnabled(WidgetTester tester) =>
      tester.widget<OutlinedButton>(find.byKey(const Key('baseButton'))).onPressed != null;

  testWidgets('daily shows 30 boxes and the target', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('box-30')), findsOneWidget);
    expect(find.byKey(const Key('box-31')), findsNothing);
    expect(find.text('1,500'), findsOneWidget);
    expect(textOf(tester, 'progress'), contains('Rs 23,250'));
  });

  testWidgets('tapping a box saves it and tapping again removes it', (tester) async {
    await open(tester);
    await tap(tester, find.byKey(const Key('box-2')));
    expect(textOf(tester, 'saved'), 'Rs 100 saved');
    expect(baseEnabled(tester), false);
    await tap(tester, find.byKey(const Key('box-2')));
    expect(textOf(tester, 'saved'), 'Rs 0 saved');
    expect(baseEnabled(tester), true);
  });

  testWidgets('start again asks first', (tester) async {
    await open(tester);
    await tap(tester, find.byKey(const Key('box-2')));
    await tap(tester, find.text('Start again'));
    await tap(tester, find.text('Cancel'));
    expect(textOf(tester, 'saved'), 'Rs 100 saved');
    await tap(tester, find.text('Start again'));
    await tap(tester, find.text('Clear boxes'));
    expect(textOf(tester, 'saved'), 'Rs 0 saved');
  });

  testWidgets('52 boxes fit with large text', (tester) async {
    await open(tester, textScale: 2);
    await tap(tester, find.byKey(const Key('tab-weekly')));
    expect(find.byKey(const Key('box-52')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
