import 'package:app/data/store.dart';
import 'package:app/state/savings_controller.dart';
import 'package:app/ui/add_saving_sheet.dart';
import 'package:app/ui/charts_screen.dart';
import 'package:app/ui/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class BrokenStore extends MemoryStore {
  @override
  Future<AppData> load() async => throw const FormatException('bad');
}

void main() {
  late DateTime clock;

  Future<SavingsController> open(WidgetTester tester, {SavingsStore? store}) async {
    clock = DateTime(2026, 12, 24, 9);
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = SavingsController(store ?? MemoryStore(), now: () => clock);
    await c.load();
    await tester.pumpWidget(MaterialApp(theme: appTheme(), home: Scaffold(body: ChartsScreen(c))));
    return c;
  }

  String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> add(WidgetTester tester, String amount) async {
    await tap(tester, find.widgetWithText(FilledButton, 'Add saving'));
    await tester.enterText(find.byKey(const Key('amountField')), amount);
    await tap(tester, find.widgetWithText(FilledButton, 'Save'));
  }

  test('amounts', () {
    expect(parseAmount('1,000'), 1000);
    for (final bad in ['', '0', '12.5', '1000001', 'abc']) {
      expect(parseAmount(bad), null, reason: bad);
    }
  });

  testWidgets('empty app shows zero and no average', (tester) async {
    await open(tester);
    expect(textOf(tester, 'total'), 'Rs 0');
    expect(textOf(tester, 'average'), '—');
  });

  testWidgets('a saving appears on every tab', (tester) async {
    await open(tester);
    await add(tester, '500');
    expect(textOf(tester, 'total'), 'Rs 500');
    await tap(tester, find.byKey(const Key('tab-weekly')));
    expect(textOf(tester, 'total'), 'Rs 500');
    expect(textOf(tester, 'goalText'), contains('Rs 2,800'));
  });

  testWidgets('a bad amount is refused with a message', (tester) async {
    final c = await open(tester);
    await add(tester, '0');
    expect(find.text('Enter a whole amount from 1 to 10,00,000'), findsOneWidget);
    expect(c.entries, isEmpty);
  });

  testWidgets('tapping a bar shows its date and amount', (tester) async {
    await open(tester);
    expect(textOf(tester, 'selLabel'), 'Today');
    await tap(tester, find.byKey(const Key('bar-0')));
    expect(textOf(tester, 'selLabel'), 'Fri 18 Dec');
    expect(textOf(tester, 'selValue'), 'Rs 0');
  });

  testWidgets('the goal can be edited', (tester) async {
    await open(tester);
    await tap(tester, find.byKey(const Key('goalButton')));
    await tester.enterText(find.byKey(const Key('numberField')), '600');
    await tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(textOf(tester, 'goalText'), contains('Rs 600'));
  });

  testWidgets('a new day is picked up when the app resumes', (tester) async {
    await open(tester);
    await add(tester, '500');
    clock = DateTime(2026, 12, 25, 9);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(textOf(tester, 'selLabel'), 'Today');
    expect(textOf(tester, 'selValue'), 'Rs 0');
    expect(textOf(tester, 'total'), 'Rs 500');
  });

  testWidgets('unreadable data shows an error instead of the screen', (tester) async {
    await open(tester, store: BrokenStore());
    expect(find.textContaining('could not be read'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add saving'), findsNothing);
  });
}
