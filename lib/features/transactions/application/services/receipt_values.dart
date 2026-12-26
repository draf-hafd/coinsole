// Nominal dan tanggal dari teks OCR. Sengaja terpisah dari `parseAmount`:
// di bukti pembayaran, titik dan koma sama-sama pemisah ribuan.

final RegExp _decimals = RegExp(r'[.,]\d{2}$');
final RegExp _grouped = RegExp(r'^(\d{1,3}([.,]\d{3})+|\d+)$');
final RegExp _rupiah = RegExp(
  r'\b(?:rp|idr)\.?\s*(\d[\do.,]*)',
  caseSensitive: false,
);

/// Nominal bila seluruh [text] adalah nominal, dengan atau tanpa `Rp`.
double? readAmount(String text) {
  var t = text
      .trim()
      .replaceFirst(RegExp(r'^(rp|idr)\.?\s*', caseSensitive: false), '')
      .replaceFirst(RegExp(r'[.,]-?$'), '');
  if (!t.contains(RegExp(r'\d'))) return null;
  t = t
      .replaceAll(RegExp('[oO]'), '0')
      .replaceFirst(_decimals, '');
  if (!_grouped.hasMatch(t)) return null;
  final digits = t.replaceAll(RegExp('[.,]'), '');
  return digits.length > 12 ? null : double.parse(digits);
}

/// Nominal berawalan `Rp`/`IDR` pertama di dalam [text].
double? findRupiah(String text) {
  for (final m in _rupiah.allMatches(text)) {
    final value = readAmount(m.group(1)!);
    if (value != null) return value;
  }
  return null;
}

/// Huruf O yang sebenarnya nol di nama item, misalnya `33OML`. `16OZ` tetap.
String fixZeros(String name) => name.replaceAllMapped(
  RegExp(r'(?<=\d)O+(?=\d|(?:ML|L|GR|G|KG)\b)', caseSensitive: false),
  (m) => '0' * m.group(0)!.length,
);

const Map<String, int> _months = {
  'januari': 1, 'january': 1, 'jan': 1, //
  'februari': 2, 'february': 2, 'feb': 2, 'peb': 2,
  'maret': 3, 'march': 3, 'mar': 3,
  'april': 4, 'apr': 4,
  'mei': 5, 'may': 5,
  'juni': 6, 'june': 6, 'jun': 6,
  'juli': 7, 'july': 7, 'jul': 7,
  'agustus': 8, 'august': 8, 'agust': 8, 'agu': 8, 'agt': 8, 'ags': 8, 'aug': 8,
  'september': 9, 'sept': 9, 'sep': 9,
  'oktober': 10, 'october': 10, 'okt': 10, 'oct': 10,
  'november': 11, 'nopember': 11, 'nov': 11, 'nop': 11,
  'desember': 12, 'december': 12, 'des': 12, 'dec': 12,
};

final RegExp _date = () {
  final month = _months.keys.join('|');
  const sep = r"[\s\-/.,']*";
  return RegExp(
    '(?<!\\d)(?:'
    '(?<d1>\\d{1,2})$sep(?<m1>$month)(?![a-z])$sep(?<y1>\\d{4}|\\d{2})'
    '|(?<![a-z])(?<m2>$month)(?![a-z])$sep(?<d2>\\d{1,2}),?\\s+(?<y2>\\d{4})'
    '|(?<y3>\\d{4})-(?<n3>\\d{1,2})-(?<d3>\\d{1,2})'
    '|(?<d4>\\d{1,2})(?<s4>[-/.])(?<n4>\\d{1,2})\\k<s4>(?<y4>\\d{4})'
    '|(?<d5>\\d{1,2})(?<s5>[-/])(?<n5>\\d{1,2})\\k<s5>(?<y5>\\d{2})'
    ')(?!\\d)',
    caseSensitive: false,
  );
}();

/// Tanggal sah pertama di [text]; tanggal setelah [today] dilewati.
DateTime? findDate(String text, DateTime today) {
  for (final m in _date.allMatches(text)) {
    String? pick(String key, int count) {
      for (var i = 1; i <= count; i++) {
        final name = '$key$i';
        if (m.groupNames.contains(name) && m.namedGroup(name) != null) {
          return m.namedGroup(name);
        }
      }
      return null;
    }

    final monthName = pick('m', 2)?.toLowerCase();
    final month =
        _months[monthName] ??
        int.parse(
          m.namedGroup('n3') ?? m.namedGroup('n4') ?? m.namedGroup('n5')!,
        );
    final day = int.parse(pick('d', 5)!);
    final rawYear = int.parse(pick('y', 5)!);
    final year = rawYear < 100 ? 2000 + rawYear : rawYear;
    final date = DateTime(year, month, day);
    final valid = date.month == month && date.day == day;
    if (valid && !date.isAfter(today)) return date;
  }
  return null;
}
