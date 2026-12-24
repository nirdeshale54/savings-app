import '../models.dart';

class Bar {
  const Bar(this.start, this.total);
  final DateTime start;
  final int total;
}

class Summary {
  const Summary(this.total, this.best, this.average, this.met, this.finished);
  final int total;
  final int best;
  final int? average;
  final int met;
  final int finished;
}

DateTime periodStart(Period p, DateTime day) => switch (p) {
      Period.daily => DateTime(day.year, day.month, day.day),
      // Weeks start on Sunday (weekday 7).
      Period.weekly => DateTime(day.year, day.month, day.day - day.weekday % 7),
      Period.monthly => DateTime(day.year, day.month),
    };

// Calendar arithmetic, so clock changes never shift a date.
DateTime _back(Period p, DateTime start, int n) => switch (p) {
      Period.daily => DateTime(start.year, start.month, start.day - n),
      Period.weekly => DateTime(start.year, start.month, start.day - 7 * n),
      Period.monthly => DateTime(start.year, start.month - n),
    };

/// Oldest first; the last bar is the current period.
List<Bar> buildBars(List<Entry> entries, Period p, DateTime today) {
  final totals = <DateTime, int>{};
  for (final e in entries) {
    final key = periodStart(p, e.date);
    totals[key] = (totals[key] ?? 0) + e.amount;
  }
  final current = periodStart(p, today);
  return [
    for (var n = p.barCount - 1; n >= 0; n--)
      Bar(_back(p, current, n), totals[_back(p, current, n)] ?? 0),
  ];
}

Summary summarize(List<Bar> bars, Period p, int goal, DateTime? firstEntry, DateTime today) {
  final current = periodStart(p, today);
  final first = firstEntry == null ? null : periodStart(p, firstEntry);
  final finished = [
    if (first != null)
      for (final b in bars)
        if (b.start.isBefore(current) && !b.start.isBefore(first)) b.total,
  ];
  var total = 0;
  var best = 0;
  for (final b in bars) {
    total += b.total;
    if (b.total > best) best = b.total;
  }
  return Summary(
    total,
    best,
    finished.isEmpty ? null : (finished.fold<int>(0, (a, b) => a + b) / finished.length).round(),
    finished.where((t) => t >= goal).length,
    finished.length,
  );
}
