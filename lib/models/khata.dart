import 'dart:math' as math;

/// Ek entry: kisi shakhs ke saath hua ek len-den.
class Transaction {
  final String id;
  final String personId;

  /// Sign convention (v1.0.1 se sahi kiya gaya):
  /// + matlab MAINE isko DIYA (paisa mere paas se gaya, uske paas dena baki).
  /// - matlab MAINE isse LIYA (paisa mere paas aaya, mujhe dena baki).
  /// Purane v1.0.0 data me sign ulta tha — load ke waqt KhataStore
  /// purane entries ka sign flip kar deta hai (dekho khata_store.dart).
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

  /// Maine isko diya (amount > 0).
  bool get isDiya => amount > 0;

  /// Maine isse liya (amount < 0).
  bool get isLiya => amount < 0;

  /// Purana naam (v1.0.0) — ab bhi kaam karta hai taaki purana code na toote.
  bool get isLena => isDiya;
  double get absAmount => amount.abs();

  Transaction copyWith({double? amount, String? note, DateTime? date}) {
    return Transaction(
      id: id,
      personId: personId,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      date: date ?? this.date,
    );
  }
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

  /// Total balance: + matlab maine isko diya hai, iske paas dena baki (usse lena).
  /// - matlab maine isse liya hai, mujhe dena baki.
  double get balance => transactions.fold(0.0, (s, t) => s + t.amount);

  /// Balance + hai: maine isko diya, ab usse lena hai.
  bool get isLena => balance > 0;

  /// Balance - hai: maine isse liya, ab mujhe dena hai.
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

/// Filter: All / Lena / Dena / Barabar.
enum KhataFilter { all, lena, dena, settled }

List<Person> filterPeople(List<Person> people, KhataFilter filter) {
  switch (filter) {
    case KhataFilter.all:
      return people;
    case KhataFilter.lena:
      return people.where((p) => p.balance > 0).toList();
    case KhataFilter.dena:
      return people.where((p) => p.balance < 0).toList();
    case KhataFilter.settled:
      return people.where((p) => p.balance == 0).toList();
  }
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

/// WhatsApp/share ke liye ek shakhs ka saaf hisaab text.
String statementText(Person person, [String Function(String)? tr]) {
  // t null ho to Hinglish default (models file ko l10n se door rakhne ke liye).
  String Function(String) t =
      tr ??
      (k) {
        switch (k) {
          case 'diyaWord':
            return 'Diya';
          case 'liyaWord':
            return 'Liya';
          case 'hisabBarabarHai':
            return 'Hisab barabar hai ✅';
          case 'koDenaBaki':
            return 'ko dena baki hai';
          case 'seLenaBaki':
            return 'se lena baki hai';
          case 'appSeBana':
            return 'Hisab-Khata app se bana';
          default:
            return k;
        }
      };
  final sorted = [...person.transactions]
    ..sort((a, b) => a.date.compareTo(b.date));
  final appName = t('appName') == 'appName' ? 'Hisab-Khata' : t('appName');
  final lines = <String>[
    '📒 $appName — ${person.name}',
    '----------------------------',
  ];
  for (final tx in sorted) {
    final kind = tx.isDiya ? t('diyaWord') : t('liyaWord');
    final note = tx.note.isEmpty ? '' : ' — ${tx.note}';
    final day = '${tx.date.day}/${tx.date.month}/${tx.date.year}';
    lines.add(
      '$day  $kind  ${tx.isDiya ? '+' : '-'}₹${tx.absAmount.toStringAsFixed(0)}$note',
    );
  }
  final bal = person.balance;
  lines.add('----------------------------');
  if (bal == 0) {
    lines.add(t('hisabBarabarHai'));
  } else if (bal > 0) {
    lines.add('${person.name} ${t('koDenaBaki')}: ₹${bal.toStringAsFixed(0)}');
  } else {
    lines.add(
      '${person.name} ${t('seLenaBaki')}: ₹${(-bal).toStringAsFixed(0)}',
    );
  }
  lines.add('');
  lines.add(t('appSeBana'));
  return lines.join('\n');
}

/// Saari entries ka sign ulta kar do (purana v1.0.0 data naye
/// Diya/Liya matlab me badalne ke liye — KhataStore load par use karta hai).
List<Person> flipAllSigns(List<Person> people) {
  return [
    for (final person in people)
      person.copyWith(
        transactions: [
          for (final tx in person.transactions) tx.copyWith(amount: -tx.amount),
        ],
      ),
  ];
}
