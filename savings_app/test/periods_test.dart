import 'package:app/logic/periods.dart';
import 'package:app/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 24);

  test('periods start on the day, Sunday, or first of month', () {
    expect(periodStart(Period.daily, DateTime(2026, 12, 24, 15)), today);
    expect(periodStart(Period.weekly, today), DateTime(2026, 12, 20));
    expect(periodStart(Period.weekly, DateTime(2026, 12, 20)), DateTime(2026, 12, 20));
    expect(periodStart(Period.monthly, today), DateTime(2026, 12, 1));
  });

  test('daily bars and summary', () {
    final entries = [
      Entry('a', 500, DateTime(2026, 12, 22)),
      Entry('b', 100, today),
    ];
    final bars = buildBars(entries, Period.daily, today);
    expect(bars.map((b) => b.total), [0, 0, 0, 0, 500, 0, 100]);
    final s = summarize(bars, Period.daily, 400, DateTime(2026, 12, 22), today);
    expect([s.total, s.best, s.average, s.met, s.finished], [600, 500, 250, 1, 2]);
  });

  test('no entries gives no average', () {
    final s = summarize(buildBars([], Period.daily, today), Period.daily, 400, null, today);
    expect([s.average, s.finished], [null, 0]);
  });

  test('month bars cross a year boundary', () {
    final bars = buildBars([], Period.monthly, DateTime(2027, 1, 31));
    expect(bars.length, 6);
    expect(bars.first.start, DateTime(2026, 8, 1));
  });

  test('entry survives json', () {
    final e = Entry('x', 50, DateTime(2026, 1, 5), box: const BoxRef(Period.weekly, 3, 1));
    final back = Entry.fromJson(e.toJson());
    expect(e.toJson()['date'], '2026-01-05');
    expect([back.id, back.amount, back.date], ['x', 50, DateTime(2026, 1, 5)]);
    expect([back.box!.tab, back.box!.number, back.box!.round], [Period.weekly, 3, 1]);
  });
}
