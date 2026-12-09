import 'package:flutter/material.dart';

import '../format.dart';
import '../models/khata.dart';
import '../theme.dart';

/// Ek shakhs ka pura hisaab — list + paisa jodne ka form.
class PersonDetailScreen extends StatefulWidget {
  final Person person;

  const PersonDetailScreen({super.key, required this.person});

  @override
  State<PersonDetailScreen> createState() => _PersonDetailScreenState();
}

class _PersonDetailScreenState extends State<PersonDetailScreen> {
  late List<Transaction> _transactions;
  bool _loading = false;

  Person get person => widget.person;

  double get _balance => _transactions.fold(0.0, (s, t) => s + t.amount);

  List<Transaction> get _sorted {
    final copy = List<Transaction>.from(_transactions);
    copy.sort((a, b) => b.date.compareTo(a.date));
    return copy;
  }

  @override
  void initState() {
    super.initState();
    _transactions = List<Transaction>.from(person.transactions);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  /// Subah wapas — jab screen band ho, updated list lautao.
  void _back() {
    Navigator.pop(context, _transactions);
  }

  Future<void> _addEntry({required bool give}) async {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    DateTime date = DateTime.now();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(give ? '💸 Tumne diya' : '💰 Tumne liya'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: amountCtrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kitna paisa? (₹) *',
                  hintText: 'Jaise 500 tax',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Kis cheez ke liye? (optional)',
                  hintText: 'Jaise chai, petrol, udhaar',
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setDialog(() => date = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: kCream,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kLine),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        size: 18,
                        color: kBrand,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatDate(date),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.edit_rounded, size: 16, color: kMuted),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(give ? 'Diya add karo' : 'Liya add karo'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final amountText = amountCtrl.text.trim().replaceAll(
      RegExp(r'[^0-9.]'),
      '',
    );
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      _snack('Sahi rakam likho (₹1 se upar)');
      return;
    }
    setState(() {
      _transactions = [
        ..._transactions,
        Transaction(
          id: newId(),
          personId: person.id,
          amount: give ? -amount : amount,
          note: noteCtrl.text.trim(),
          date: date,
        ),
      ];
    });
    final nowBal = _balance;
    _snack(
      give
          ? '${money(amount)} diya gaya — ab ${nowBal == 0 ? 'hisab barabar' : 'balance ${money(nowBal.abs())} ${balanceText(nowBal).toLowerCase()}'}'
          : '${money(amount)} liya gaya — ab balance ${money(nowBal.abs())} ${balanceText(nowBal).toLowerCase()}',
    );
  }

  Future<void> _deleteEntry(Transaction tx) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Ye entry delete karein?'),
        content: Text(
          '${tx.isLena ? 'Liya' : 'Diya'} ${money(tx.absAmount)}'
          '${tx.note.isEmpty ? '' : ' (${tx.note})'} hamesha ke liye delete ho jayegi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(
      () => _transactions = _transactions.where((t) => t.id != tx.id).toList(),
    );
    _snack('Entry delete ho gayi');
  }

  Future<void> _settle() async {
    final bal = _balance;
    if (bal == 0) {
      _snack('Hisab pehle se barabar hai ✅');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hisab barabar karein?'),
        content: Text(
          bal > 0
              ? '${person.name} se ${money(bal)} lena baki hai. Barabar karne se ek entry ban jayegi aur balance 0 ho jayega.'
              : '${person.name} ko ${money(-bal)} dena baki hai. Barabar karne se ek entry ban jayegi aur balance 0 ho jayega.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Barabar kar do'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      _transactions = [
        ..._transactions,
        Transaction(
          id: newId(),
          personId: person.id,
          amount: -bal,
          note: 'Hisab barabar kiya',
          date: DateTime.now(),
        ),
      ];
    });
    _snack('Hisab barabar ho gaya ✅');
  }

  @override
  Widget build(BuildContext context) {
    final bal = _balance;
    final color = balanceColor(bal);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _back,
          ),
          title: Text(person.name),
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF082F27),
                        kBrandDark,
                        Color(0xFF10604D),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: Colors.white24,
                            child: Text(
                              initialsOf(person.name),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  person.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: displayStyle(
                                    size: 22,
                                    color: Colors.white,
                                    height: 1.15,
                                  ),
                                ),
                                if (person.phone.isNotEmpty)
                                  Text(
                                    person.phone,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFA9C8BC),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: Colors.white24),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bal == 0
                                    ? 'Hisab barabar hai'
                                    : bal > 0
                                    ? 'Usse lena hai'
                                    : 'Usko dena hai',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFF0C48C),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                bal == 0 ? '₹0' : money(bal.abs()),
                                style: displayStyle(
                                  size: 30,
                                  color: Colors.white,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          if (bal != 0)
                            TextButton.icon(
                              onPressed: _settle,
                              icon: const Icon(
                                Icons.handshake_rounded,
                                size: 17,
                              ),
                              label: const Text('Barabar karo'),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: Colors.white24,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: FilledButton.icon(
                          onPressed: () => _addEntry(give: false),
                          icon: const Icon(Icons.add_rounded, size: 19),
                          label: const Text('Liya (paisa aaya)'),
                          style: FilledButton.styleFrom(
                            backgroundColor: kGreen,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: FilledButton.icon(
                          onPressed: () => _addEntry(give: true),
                          icon: const Icon(Icons.remove_rounded, size: 19),
                          label: const Text('Diya (paisa gaya)'),
                          style: FilledButton.styleFrom(
                            backgroundColor: kAccent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _transactions.isEmpty
                    ? _empty()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: _sorted.length,
                        itemBuilder: (context, index) {
                          final tx = _sorted[index];
                          return _txTile(tx);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('💸', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 12),
            Text(
              'Abhi koi hisaab nahi',
              style: displayStyle(size: 20),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Upar se "Liya" ya "Diya" dabakar pehli entry jodo.\nJaise chai ke ₹20, petrol ke ₹500, udhaar ke ₹2000.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: kMuted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _txTile(Transaction tx) {
    final isLena = tx.isLena;
    final color = isLena ? kGreen : kRed;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kLine),
      ),
      child: ListTile(
        onLongPress: () => _deleteEntry(tx),
        leading: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isLena ? const Color(0xFFE8F3EE) : const Color(0xFFFBEEE8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            isLena ? '⬇️' : '⬆️',
            style: const TextStyle(fontSize: 16),
          ),
        ),
        title: Text(
          tx.note.isEmpty ? (isLena ? 'Liya gaya' : 'Diya gaya') : tx.note,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${humanDate(tx.date)} • ${formatTime(tx.date)}',
          style: const TextStyle(fontSize: 11, color: kMuted),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${isLena ? '+' : '−'}${money(tx.absAmount)}',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_rounded, size: 17, color: kMuted),
              tooltip: 'Delete',
              onPressed: () => _deleteEntry(tx),
            ),
          ],
        ),
      ),
    );
  }
}
