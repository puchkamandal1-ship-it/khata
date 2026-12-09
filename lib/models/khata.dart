import 'dart:math' as math;

/// Ek entry: kisi shakhs ke saath hua ek len-den.
class Transaction {
  final String id;
  final String personId;

  /// + matlab paisa aaya (lena), - matlab paisa gaya (dena).
  final double amount;
  final String note;
  final DateTime date;

  const Transaction({
    required this.id,
    required this.personId,
    required this.amount,
    this.note = '',
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'personId': personId,
    'amount': amount,
    'note': note,
    'date': date.toIso8601String(),
  };

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: '${json['id'] ?? ''}',
      personId: '${json['personId'] ?? ''}',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      note: '${json['note'] ?? ''}',
      date: DateTime.tryParse('${json['date'] ?? ''}') ?? DateTime.now(),
    );
  }

  bool get isLena => amount > 0;
  double get absAmount => amount.abs();
}

/// Ek shakhs + uske saath saare len-den.
class Person {
  final String id;
  final String name;
  final String phone;
  final String? colorHex;
  final DateTime createdAt;
  final List<Transaction> transactions;

  const Person({
    required this.id,
    required this.name,
    this.phone = '',
    this.colorHex,
    required this.createdAt,
    this.transactions = const [],
  });

  /// Total balance: + matlab usse lena hai, - matlab usko dena hai.
  double get balance => transactions.fold(0.0, (s, t) => s + t.amount);

  bool get isLena => balance > 0;
  bool get isDena => balance < 0;
  bool get isSettled => balance == 0;

  double get absBalance => balance.abs();

  Person copyWith({
    String? name,
    String? phone,
    String? colorHex,
    List<Transaction>? transactions,
  }) {
    return Person(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      colorHex: colorHex ?? this.colorHex,
      createdAt: createdAt,
      transactions: transactions ?? this.transactions,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'colorHex': colorHex,
    'createdAt': createdAt.toIso8601String(),
    'transactions': transactions.map((t) => t.toJson()).toList(),
  };

  factory Person.fromJson(Map<String, dynamic> json) {
    final raw = json['transactions'];
    final list = <Transaction>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          list.add(Transaction.fromJson(item.cast<String, dynamic>()));
        }
      }
    }
    return Person(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      phone: '${json['phone'] ?? ''}',
      colorHex: json['colorHex'] as String?,
      createdAt:
          DateTime.tryParse('${json['createdAt'] ?? ''}') ?? DateTime.now(),
      transactions: list,
    );
  }
}

/// Summary: kitna lena hai, kitna dena hai.
class KhataSummary {
  final double totalLena;
  final double totalDena;
  final int lenaCount;
  final int denaCount;
  final int settledCount;

  const KhataSummary({
    required this.totalLena,
    required this.totalDena,
    required this.lenaCount,
    required this.denaCount,
    required this.settledCount,
  });
}

KhataSummary summarize(List<Person> people) {
  var lena = 0.0;
  var dena = 0.0;
  var lc = 0;
  var dc = 0;
  var sc = 0;
  for (final p in people) {
    if (p.balance > 0) {
      lena += p.balance;
      lc++;
    } else if (p.balance < 0) {
      dena += -p.balance;
      dc++;
    } else {
      sc++;
    }
  }
  return KhataSummary(
    totalLena: lena,
    totalDena: dena,
    lenaCount: lc,
    denaCount: dc,
    settledCount: sc,
  );
}

/// Search: naam ya phone number match ho.
List<Person> searchPeople(List<Person> people, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return people;
  return people
      .where(
        (p) =>
            p.name.toLowerCase().contains(q) ||
            p.phone.replaceAll(' ', '').contains(q.replaceAll(' ', '')),
      )
      .toList();
}

/// Sort: sabse zyada balance pehle.
List<Person> sortedByBalance(List<Person> people) {
  final copy = List<Person>.from(people);
  copy.sort((a, b) => b.absBalance.compareTo(a.absBalance));
  return copy;
}

/// Ek hi naam ke alag-alag 'Person' id ban jane se bachne ke liye.
/// (Yahan sirf helper hai, asal check screen me hota hai.)
String newId() =>
    DateTime.now().microsecondsSinceEpoch.toString() +
    math.Random().nextInt(100000).toString();
