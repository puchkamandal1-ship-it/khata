/// ₹ amount ko Indian style me likhta hai — jaise ₹1,00,000.
/// (intl package ki zaroorat nahi, taaki tool/check.dart bhi chal jaye.)
String money(num value) {
  final negative = value < 0;
  final digits = value.abs().round().toString();
  if (digits.length <= 3) {
    return '${negative ? '−' : ''}₹$digits';
  }
  final last3 = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${negative ? '−' : ''}₹${parts.join(',')},$last3';
}

String moneyAbs(double value) => money(value.abs());

/// App ka abhi wala version. Naya release banate waqt pubspec.yaml
/// ke `version:` ke saath-saath ye bhi badal dein.
const String kAppVersion = '1.0.0';

/// 'v1.0.10' vs '1.0.2' jaise version compare karta hai.
/// Pehla bada ho to positive, chhota ho to negative, barabar 0.
int compareVersions(String a, String b) {
  List<int> parse(String v) => v
      .trim()
      .replaceFirst(RegExp(r'^v', caseSensitive: false), '')
      .split('+')
      .first
      .split('.')
      .map((p) => int.tryParse(p) ?? 0)
      .toList();
  final pa = parse(a);
  final pb = parse(b);
  final len = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < len; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x - y;
  }
  return 0;
}

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _weekdays = [
  'Som',
  'Mangal',
  'Budh',
  'Guru',
  'Shukra',
  'Shani',
  'Ravi',
];

String formatDate(DateTime d) =>
    '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

String formatDateShort(DateTime d) =>
    '${d.day} ${_months[d.month - 1]} ${d.year}';

String formatTime(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Aaj / Kal / tarikh — friendly style.
String humanDate(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(d.year, d.month, d.day);
  final diff = date.difference(today).inDays;
  if (diff == 0) return 'Aaj';
  if (diff == -1) return 'Kal';
  if (diff == 1) return 'Kal (aane wala)';
  return formatDateShort(d);
}

/// Naam ke pehle akshar (avatar ke liye).
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty);
  if (parts.isEmpty) return '?';
  final first = parts.first[0].toUpperCase();
  if (parts.length == 1) return first;
  return first + parts.elementAt(1)[0].toUpperCase();
}
