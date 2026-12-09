import '../lib/format.dart';
import '../lib/models/khata.dart';

int failures = 0;

void expect(bool ok, String label) {
  if (!ok) {
    failures++;
    print('FAIL: $label');
  } else {
    print('ok: $label');
  }
}

void main() {
  // ------------------------------------------------ balance logic
  final ramesh = Person(
    id: '1',
    name: 'Ramesh',
    createdAt: DateTime(2026, 1, 1),
    transactions: [
      Transaction(
        id: 'a',
        personId: '1',
        amount: 500,
        date: DateTime(2026, 1, 2),
      ),
      Transaction(
        id: 'b',
        personId: '1',
        amount: -200,
        date: DateTime(2026, 1, 3),
      ),
      Transaction(
        id: 'c',
        personId: '1',
        amount: 100,
        date: DateTime(2026, 1, 4),
      ),
    ],
  );
  expect(ramesh.balance == 400, '500-200+100 = 400 lena');
  expect(ramesh.isLena, 'Ramesh se lena hai');

  final sita = Person(
    id: '2',
    name: 'Sita',
    createdAt: DateTime(2026, 1, 1),
    transactions: [
      Transaction(
        id: 'd',
        personId: '2',
        amount: -1000,
        date: DateTime(2026, 1, 2),
      ),
    ],
  );
  expect(sita.balance == -1000, 'Sita ko 1000 dena hai');
  expect(sita.isDena, 'Sita ko dena hai');

  final barabar = Person(
    id: '3',
    name: 'Gita',
    createdAt: DateTime(2026, 1, 1),
    transactions: [
      Transaction(
        id: 'e',
        personId: '3',
        amount: 300,
        date: DateTime(2026, 1, 2),
      ),
      Transaction(
        id: 'f',
        personId: '3',
        amount: -300,
        date: DateTime(2026, 1, 3),
      ),
    ],
  );
  expect(barabar.balance == 0, '300-300 = 0 barabar');
  expect(barabar.isSettled, 'Gita ka hisab barabar');

  // ------------------------------------------------ summary
  final summary = summarize([ramesh, sita, barabar]);
  expect(summary.totalLena == 400, 'total lena 400');
  expect(summary.totalDena == 1000, 'total dena 1000');
  expect(summary.lenaCount == 1, '1 log se lena');
  expect(summary.denaCount == 1, '1 log ko dena');
  expect(summary.settledCount == 1, '1 ka hisab barabar');

  // ------------------------------------------------ search + sort
  expect(
    searchPeople([ramesh, sita], 'ram').single.name == 'Ramesh',
    'naam se search',
  );
  expect(searchPeople([ramesh, sita], 'xyz').isEmpty, 'na mile to khali');
  final sorted = sortedByBalance([ramesh, sita, barabar]);
  expect(sorted.first.name == 'Sita', 'sabse bada balance pehle');

  // ------------------------------------------------ save/load (json round-trip)
  final restored = Person.fromJson(ramesh.toJson());
  expect(restored.balance == 400, 'json se balance wapas');
  expect(restored.transactions.length == 3, 'json me 3 entries');

  // ------------------------------------------------ empty + edge cases
  final empty = Person(id: '9', name: 'Naya', createdAt: DateTime.now());
  expect(empty.balance == 0, 'bina entry balance 0');
  expect(compareVersions('v1.0.10', '1.0.2') > 0, 'version compare bada');
  expect(compareVersions('1.0.0', '1.0.0') == 0, 'version compare barabar');
  expect(initialsOf('Ramesh Gupta') == 'RG', 'initials RG');
  expect(initialsOf('Sita') == 'S', 'ek naam initials');

  print('');
  print(failures == 0 ? 'SAB TEST PASS ✅' : '$failures TEST FAIL ❌');
  if (failures > 0) throw StateError('tests failed');
}
