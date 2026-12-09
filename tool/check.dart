import '../lib/format.dart';
import '../lib/models/khata.dart';
import '../lib/l10n/language.dart';
import '../lib/l10n/strings.dart';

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
  // Naya matlab: + = maine DIYA, - = maine LIYA.
  expect(ramesh.balance == 400, 'maine 600 diya, 200 liya = net 400 diya');
  expect(ramesh.isLena, 'Ramesh ko dena baki, mujhe usse lena hai');
  expect(ramesh.transactions.first.isDiya, 'pehli entry (+) matlab maine diya');
  expect(ramesh.transactions[1].isLiya, 'dusri entry (−) matlab maine liya');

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
  expect(sita.balance == -1000, 'maine Sita se 1000 liya = mujhe dena hai');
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
  expect(summary.totalLena == 400, 'total lena (Ramesh se) 400');
  expect(summary.totalDena == 1000, 'total dena (Sita ko) 1000');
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

  // ------------------------------------------------ purana v1.0.0 data flip
  final oldStyle = Person(
    id: 'old',
    name: 'Purana',
    createdAt: DateTime(2026, 1, 1),
    transactions: [
      // v1.0.0 me "Diya" button -amount rakhta tha:
      Transaction(
        id: 'o1',
        personId: 'old',
        amount: -500,
        date: DateTime(2026, 1, 2),
      ),
    ],
  );
  final flipped = flipAllSigns([oldStyle]).single;
  expect(flipped.balance == 500, 'purana -500 ab +500 (maine diya) ban gaya');
  expect(flipped.transactions.first.isDiya, 'flip ke baad isDiya true');

  // ------------------------------------------------ filters + statement
  expect(
    filterPeople([ramesh, sita, barabar], KhataFilter.lena).length == 1,
    'lena filter 1',
  );
  expect(
    filterPeople([ramesh, sita, barabar], KhataFilter.dena).length == 1,
    'dena filter 1',
  );
  expect(
    filterPeople([ramesh, sita, barabar], KhataFilter.settled).length == 1,
    'barabar filter 1',
  );
  expect(
    filterPeople([ramesh, sita, barabar], KhataFilter.all).length == 3,
    'all filter 3',
  );
  final stmt = statementText(ramesh);
  expect(stmt.contains('Ramesh'), 'statement me naam hai');
  expect(stmt.contains('Diya'), 'statement me Diya hai');
  expect(stmt.contains('Liya'), 'statement me Liya hai');
  expect(stmt.contains('400'), 'statement me balance hai');
  final stmtSettled = statementText(barabar);
  expect(stmtSettled.contains('barabar'), 'statement me barabar likha hai');

  // ------------------------------------------------ languages
  final langs = AppLanguage.values;
  expect(langs.length == 4, '4 languages hain');
  for (final lang in langs) {
    final table = stringsFor(lang);
    expect(table.length >= 80, '${lang.name} me 80+ strings hain');
    expect(table['appName']?.isNotEmpty ?? false, '${lang.name} appName hai');
    expect(table['diyaWord']?.isNotEmpty ?? false, '${lang.name} diyaWord hai');
    expect(table['settings']?.isNotEmpty ?? false, '${lang.name} settings hai');
  }
  expect(
    AppLanguageX.fromCode('hindi') == AppLanguage.hindi,
    'hindi code -> hindi',
  );
  expect(
    AppLanguageX.fromCode('bn') == AppLanguage.bengali,
    'bn code -> bengali',
  );
  expect(
    AppLanguageX.fromCode('en') == AppLanguage.english,
    'en code -> english',
  );
  expect(
    AppLanguageX.fromCode('hinglish') == AppLanguage.hinglish,
    'hinglish code -> hinglish',
  );
  expect(
    AppLanguageX.fromCode(null) == AppLanguage.hinglish,
    'null code -> hinglish default',
  );
  expect(
    AppLanguageX.fromCode('xx') == AppLanguage.hinglish,
    'galat code -> hinglish default',
  );

  print('');
  print(failures == 0 ? 'SAB TEST PASS ✅' : '$failures TEST FAIL ❌');
  if (failures > 0) throw StateError('tests failed');
}
