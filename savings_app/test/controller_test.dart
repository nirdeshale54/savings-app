import 'package:app/data/store.dart';
import 'package:app/models.dart';
import 'package:app/state/savings_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FailingStore extends MemoryStore {
  @override
  Future<void> save(AppData data) async => throw StateError('disk full');
}

void main() {
  DateTime now() => DateTime(2026, 12, 24, 9);
  late MemoryStore store;
  late SavingsController c;

  setUp(() async {
    store = MemoryStore();
    c = SavingsController(store, now: now);
    await c.load();
  });

  test('ticking a box adds a saving and locks the base', () async {
    await c.toggleBox(Period.daily, 2);
    expect([c.entries.single.amount, c.boxSaved(Period.daily), c.isTicked(Period.daily, 2)], [100, 100, true]);
    expect(await c.setBase(Period.daily, 80), false);
  });

  test('deleting a box entry unticks the box', () async {
    await c.toggleBox(Period.daily, 2);
    await c.deleteEntry(c.entries.single.id);
    expect(c.isTicked(Period.daily, 2), false);
  });

  test('start again clears boxes and keeps savings', () async {
    await c.toggleBox(Period.daily, 3);
    await c.startAgain(Period.daily);
    expect([c.entries.length, c.boxDone(Period.daily)], [1, 0]);
  });

  test('targets', () {
    expect(c.boxTarget(Period.daily), 23250);
    expect(c.boxTarget(Period.weekly), 68900);
    expect(c.boxTarget(Period.monthly), 3900);
  });

  test('two quick taps leave the box unticked with no entry', () async {
    await Future.wait([c.toggleBox(Period.monthly, 1), c.toggleBox(Period.monthly, 1)]);
    expect([c.entries.length, c.isTicked(Period.monthly, 1)], [0, false]);
  });

  test('bad amounts and future dates are refused', () {
    expect(() => c.addSaving(0, c.today), throwsArgumentError);
    expect(() => c.addSaving(1000001, c.today), throwsArgumentError);
    expect(() => c.addSaving(10, DateTime(2026, 12, 25)), throwsArgumentError);
  });

  test('entries are newest first and data survives a restart', () async {
    await c.addSaving(10, DateTime(2026, 12, 1));
    await c.addSaving(20, c.today);
    await c.setGoal(Period.daily, 600);
    await c.setBase(Period.weekly, 80);
    final again = SavingsController(store, now: now);
    await again.load();
    expect(again.entries.map((e) => e.amount), [20, 10]);
    expect([again.goal(Period.daily), again.base(Period.weekly)], [600, 80]);
  });

  test('a failed save changes nothing', () async {
    final f = SavingsController(FailingStore(), now: now);
    await f.load();
    await expectLater(f.addSaving(10, f.today), throwsStateError);
    expect(f.entries, isEmpty);
  });

  test('unreadable data is reported and never overwritten', () async {
    SharedPreferences.setMockInitialValues({'savings_v1': 'not json'});
    final p = SavingsController(PrefsStore(), now: now);
    await p.load();
    expect(p.loadError, isNotNull);
    await expectLater(p.addSaving(10, p.today), throwsStateError);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('savings_v1'), 'not json');
  });
}
