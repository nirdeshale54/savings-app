import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';

Map<Period, int> _perPeriod(int daily, int weekly, int monthly) =>
    {Period.daily: daily, Period.weekly: weekly, Period.monthly: monthly};

/// Everything the app keeps.
class AppData {
  AppData(this.entries, this.goals, this.bases, this.rounds);

  factory AppData.initial() =>
      AppData([], _perPeriod(400, 2800, 12000), _perPeriod(50, 50, 50), _perPeriod(1, 1, 1));

  /// Throws [FormatException] if the text is not a saved record.
  factory AppData.decode(String text) {
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      Map<Period, int> read(String key) {
        final m = j[key] as Map<String, dynamic>;
        return {for (final p in Period.values) p: m[p.name] as int};
      }

      return AppData(
        [for (final e in j['entries'] as List) Entry.fromJson(e as Map<String, dynamic>)],
        read('goals'),
        read('bases'),
        read('rounds'),
      );
    } catch (e) {
      throw FormatException('Saved data cannot be read: $e');
    }
  }

  final List<Entry> entries;
  final Map<Period, int> goals;
  final Map<Period, int> bases;
  final Map<Period, int> rounds;

  String encode() {
    Map<String, int> write(Map<Period, int> m) => {for (final e in m.entries) e.key.name: e.value};
    return jsonEncode({
      'entries': [for (final e in entries) e.toJson()],
      'goals': write(goals),
      'bases': write(bases),
      'rounds': write(rounds),
    });
  }

  AppData copyWith({
    List<Entry>? entries,
    Map<Period, int>? goals,
    Map<Period, int>? bases,
    Map<Period, int>? rounds,
  }) =>
      AppData(entries ?? this.entries, goals ?? this.goals, bases ?? this.bases, rounds ?? this.rounds);
}

abstract class SavingsStore {
  Future<AppData> load();
  Future<void> save(AppData data);
}

class PrefsStore implements SavingsStore {
  static const _key = 'savings_v1';

  @override
  Future<AppData> load() async {
    final text = (await SharedPreferences.getInstance()).getString(_key);
    return text == null ? AppData.initial() : AppData.decode(text);
  }

  @override
  Future<void> save(AppData data) async {
    final ok = await (await SharedPreferences.getInstance()).setString(_key, data.encode());
    if (!ok) throw StateError('The phone did not save the data.');
  }
}

/// Keeps data for the life of the object. Used in tests.
class MemoryStore implements SavingsStore {
  String? _text;

  @override
  Future<AppData> load() async => _text == null ? AppData.initial() : AppData.decode(_text!);

  @override
  Future<void> save(AppData data) async => _text = data.encode();
}
