enum Period {
  daily(7, 30),
  weekly(6, 52),
  monthly(6, 12);

  const Period(this.barCount, this.boxCount);
  final int barCount;
  final int boxCount;
}

/// The box chart box that created an entry.
class BoxRef {
  const BoxRef(this.tab, this.number, this.round);
  final Period tab;
  final int number;
  final int round;
}

class Entry {
  Entry(this.id, this.amount, this.date, {this.box});

  factory Entry.fromJson(Map<String, dynamic> j) {
    final b = j['box'] as Map<String, dynamic>?;
    return Entry(
      j['id'] as String,
      j['amount'] as int,
      DateTime.parse(j['date'] as String),
      box: b == null
          ? null
          : BoxRef(Period.values.byName(b['tab'] as String), b['number'] as int, b['round'] as int),
    );
  }

  final String id;
  final int amount;
  final DateTime date;
  final BoxRef? box;

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'date': '${date.year}-${_two(date.month)}-${_two(date.day)}',
        if (box != null) 'box': {'tab': box!.tab.name, 'number': box!.number, 'round': box!.round},
      };
}

String _two(int n) => n.toString().padLeft(2, '0');
