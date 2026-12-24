import 'package:flutter/foundation.dart';

import '../data/store.dart';
import '../logic/periods.dart';
import '../models.dart';

const maxAmount = 1000000;
const maxGoal = 10000000;
const maxBase = 10000;

class SavingsController extends ChangeNotifier {
  SavingsController(this._store, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final SavingsStore _store;
  final DateTime Function() _now;

  AppData _data = AppData.initial();
  bool _loaded = false;
  String? _loadError;
  Future<void> _queue = Future.value();
  int _sequence = 0;

  bool get loaded => _loaded;
  String? get loadError => _loadError;
  DateTime get today => periodStart(Period.daily, _now());

  /// Newest date first; on the same date, the latest added first.
  List<Entry> get entries {
    final list = _data.entries.reversed.toList();
    final order = {for (var i = 0; i < list.length; i++) list[i].id: i};
    list.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : order[a.id]!.compareTo(order[b.id]!);
    });
    return list;
  }

  DateTime? get firstEntryDate {
    DateTime? first;
    for (final e in _data.entries) {
      if (first == null || e.date.isBefore(first)) first = e.date;
    }
    return first;
  }

  int goal(Period p) => _data.goals[p]!;
  int base(Period p) => _data.bases[p]!;

  Iterable<Entry> _ticked(AppData d, Period p) =>
      d.entries.where((e) => e.box != null && e.box!.tab == p && e.box!.round == d.rounds[p]);

  bool isTicked(Period p, int n) => _ticked(_data, p).any((e) => e.box!.number == n);
  int boxSaved(Period p) => _ticked(_data, p).fold(0, (sum, e) => sum + e.amount);
  int boxDone(Period p) => _ticked(_data, p).length;
  int boxTarget(Period p) => base(p) * p.boxCount * (p.boxCount + 1) ~/ 2;
  bool isBaseLocked(Period p) => _ticked(_data, p).isNotEmpty;

  Future<void> load() async {
    try {
      _data = await _store.load();
      _loadError = null;
    } catch (e) {
      _loadError = 'Your saved records could not be read. Nothing has been changed.';
    }
    _loaded = true;
    notifyListeners();
  }

  // Changes run one at a time, and memory changes only after the save worked.
  Future<void> _apply(AppData Function(AppData current) change) {
    final result = _queue.then((_) async {
      if (_loadError != null) throw StateError(_loadError!);
      final next = change(_data);
      await _store.save(next);
      _data = next;
      notifyListeners();
    });
    _queue = result.catchError((_) {});
    return result;
  }

  String _newId() => '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';

  static void _check(int value, int max, String name) {
    if (value < 1 || value > max) throw ArgumentError.value(value, name, 'must be 1 to $max');
  }

  Future<void> addSaving(int amount, DateTime date) {
    _check(amount, maxAmount, 'amount');
    final day = periodStart(Period.daily, date);
    if (day.isAfter(today)) throw ArgumentError.value(date, 'date', 'is in the future');
    return _apply((d) => d.copyWith(entries: [...d.entries, Entry(_newId(), amount, day)]));
  }

  Future<void> deleteEntry(String id) =>
      _apply((d) => d.copyWith(entries: d.entries.where((e) => e.id != id).toList()));

  Future<void> toggleBox(Period p, int n) => _apply((d) {
        final ticked = _ticked(d, p).where((e) => e.box!.number == n).map((e) => e.id).toSet();
        return d.copyWith(
          entries: ticked.isNotEmpty
              ? d.entries.where((e) => !ticked.contains(e.id)).toList()
              : [
                  ...d.entries,
                  Entry(_newId(), n * d.bases[p]!, today, box: BoxRef(p, n, d.rounds[p]!)),
                ],
        );
      });

  /// False when a box in this tab is ticked.
  Future<bool> setBase(Period p, int value) async {
    _check(value, maxBase, 'base');
    var changed = false;
    await _apply((d) {
      if (_ticked(d, p).isNotEmpty) return d;
      changed = true;
      return d.copyWith(bases: {...d.bases, p: value});
    });
    return changed;
  }

  Future<void> setGoal(Period p, int value) {
    _check(value, maxGoal, 'goal');
    return _apply((d) => d.copyWith(goals: {...d.goals, p: value}));
  }

  Future<void> startAgain(Period p) =>
      _apply((d) => d.copyWith(rounds: {...d.rounds, p: d.rounds[p]! + 1}));
}
