import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/domain/system_category.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';

double? parseAmount(String token) {
  final t = token.trim().toLowerCase();
  if (!_numeric.hasMatch(t)) return null;

  double? value;
  if (t.endsWith('jt')) {
    value = _decimal(t.substring(0, t.length - 2), 1000000);
  } else if (t.endsWith('k')) {
    value = _decimal(t.substring(0, t.length - 1), 1000);
  } else if (_thousands.hasMatch(t)) {
    value = double.tryParse(t.replaceAll('.', ''));
  } else {
    value = double.tryParse(t.replaceAll(',', '.'));
  }
  if (value == null || value < 1) return null;
  if (value.truncate().toString().length > 12) return null;
  return value;
}

double? _decimal(String raw, int factor) {
  final base = double.tryParse(raw.replaceAll(',', '.'));
  if (base == null) return null;
  return (base * factor).roundToDouble();
}

final RegExp _numeric = RegExp(r'^\d[\d.,]*(k|jt)?$');
final RegExp _thousands = RegExp(r'^\d{1,3}(\.\d{3})+$');
final RegExp _dateToken = RegExp(r'^\d{1,2}(/\d{1,2}(/(\d{2}|\d{4}))?)?$');

class CategoryAlias {
  const CategoryAlias({
    required this.id,
    required this.normalizedName,
    required this.type,
    this.uniqueWords = const {},
  });

  final int id;
  final String normalizedName;
  final String type;
  final Set<String> uniqueWords;

  List<String> get nameWords => normalizedName.split(' ');

  bool matchesType(bool isIncome) =>
      type == 'both' || type == (isIncome ? 'income' : 'expense');
}

String normalizeLineText(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

List<AccountAlias> buildAccountAliases(
  Iterable<({int id, String name})> accounts,
) {
  final list = accounts.toList();
  final wordsOf = {
    for (final a in list) a.id: normalizeLineText(a.name).split(' ').toSet(),
  };
  return [
    for (final a in list)
      AccountAlias(
        id: a.id,
        normalizedName: normalizeLineText(a.name),
        uniqueWords: {
          for (final w in wordsOf[a.id]!)
            if (list.every((o) => o.id == a.id || !wordsOf[o.id]!.contains(w)))
              w,
        },
      ),
  ];
}

List<CategoryAlias> buildCategoryAliases(Iterable<CategoryModel> categories) {
  final list = [
    for (final c in categories)
      if (!isSystemCategory(c)) c,
  ];
  final wordsOf = {
    for (final c in list) c.id: normalizeLineText(c.name).split(' ').toSet(),
  };
  return [
    for (final c in list)
      CategoryAlias(
        id: c.id,
        normalizedName: normalizeLineText(c.name),
        type: c.type,
        uniqueWords: {
          for (final w in wordsOf[c.id]!)
            if (RegExp(r'[a-z0-9]').hasMatch(w) &&
                list.every((o) => o.id == c.id || !wordsOf[o.id]!.contains(w)))
              w,
        },
      ),
  ];
}

class LineEntryParser {
  const LineEntryParser();

  ParsedLine parse(
    String line, {
    required DateTime today,
    required List<AccountAlias> accounts,
    List<CategoryAlias> categories = const [],
  }) {
    final tokens = <String>[];
    final spans = <(int, int)>[];
    for (final m in RegExp(r'[^\s>]+|>').allMatches(line)) {
      tokens.add(m.group(0)!);
      spans.add((m.start, m.end));
    }
    if (tokens.isEmpty) return const BlankLine();

    if (tokens.length == 1 && _dateToken.hasMatch(tokens.first)) {
      return _parseDate(tokens.first, today);
    }

    var isIncome = false;
    var forced = false;
    final first = tokens.first;
    if (first.startsWith('+') || first.startsWith('-')) {
      isIncome = first.startsWith('+');
      forced = true;
      if (first.length == 1) {
        tokens.removeAt(0);
        spans.removeAt(0);
      } else {
        tokens[0] = first.substring(1);
        spans[0] = (spans[0].$1 + 1, spans[0].$2);
      }
    }

    if (!forced) {
      final head = _matchAt(tokens, 0, accounts);
      if (head != null) {
        return _parseTransfer(tokens, spans, head, accounts);
      }
    }
    return _parseEntry(tokens, spans, isIncome, accounts, categories);
  }

  ParsedLine _parseDate(String token, DateTime today) {
    final parts = token.split('/').map(int.parse).toList();
    final day = parts[0];
    final month = parts.length > 1 ? parts[1] : today.month;
    var year = today.year;
    if (parts.length > 2) {
      year = token.split('/')[2].length == 2 ? 2000 + parts[2] : parts[2];
    }
    final date = DateTime(year, month, day);
    final valid = date.year == year && date.month == month && date.day == day;
    if (!valid) return const DateLine(issues: [LineIssue.invalidDate]);
    return DateLine(date: date);
  }

  ParsedLine _parseTransfer(
    List<String> tokens,
    List<(int, int)> spans,
    _Match from,
    List<AccountAlias> accounts,
  ) {
    var i = from.length;
    int? to;
    var hasArrow = false;
    final highlights = <LineHighlight>[
      LineHighlight(
        start: spans[0].$1,
        end: spans[from.length - 1].$2,
        kind: HighlightKind.account,
        id: from.id,
      ),
    ];
    if (i < tokens.length && tokens[i] == '>') {
      hasArrow = true;
      final dest = _matchAt(tokens, i + 1, accounts);
      if (dest != null) {
        to = dest.id;
        highlights.add(
          LineHighlight(
            start: spans[i + 1].$1,
            end: spans[i + dest.length].$2,
            kind: HighlightKind.account,
            id: dest.id,
          ),
        );
        i += 1 + dest.length;
      } else {
        i += 1;
      }
    }

    final rest = tokens.sublist(i);
    var fee = 0.0;
    final admAt = rest.indexOf('adm');
    if (admAt >= 0 && admAt + 1 < rest.length) {
      fee = parseAmount(rest[admAt + 1]) ?? 0;
      rest.removeRange(admAt, admAt + 2);
    }

    final amountAt = _lastNumeric(rest);
    double? amount;
    if (amountAt >= 0) {
      amount = parseAmount(rest[amountAt]);
      rest.removeAt(amountAt);
    }

    final issues = <LineIssue>[
      if (amount == null) LineIssue.noPrice,
      if (!hasArrow || to == null) LineIssue.needDestination,
      if (to != null && to == from.id) LineIssue.sameAccount,
    ];
    return TransferLine(
      fromAccountId: from.id,
      toAccountId: to,
      amount: amount,
      fee: fee,
      description: rest.where((t) => t != '>').join(' '),
      issues: _ordered(issues),
      highlights: highlights,
    );
  }

  ParsedLine _parseEntry(
    List<String> tokens,
    List<(int, int)> spans,
    bool isIncome,
    List<AccountAlias> accounts,
    List<CategoryAlias> categories,
  ) {
    _Match? account;
    var accountStart = -1;
    for (var i = 1; i < tokens.length; i++) {
      if (_numeric.hasMatch(tokens[i].toLowerCase())) continue;
      final m = _matchAt(tokens, i, accounts);
      if (m == null) continue;
      final better =
          account == null ||
          i + m.length > accountStart + account.length ||
          (i + m.length == accountStart + account.length && i < accountStart);
      if (better) {
        account = m;
        accountStart = i;
      }
    }

    _Match? category;
    var categoryStart = -1;
    for (var i = 1; i < tokens.length; i++) {
      if (_numeric.hasMatch(tokens[i].toLowerCase())) continue;
      final m = _matchCategoryAt(tokens, i, categories, isIncome);
      if (m == null) continue;
      final overlaps =
          account != null &&
          i < accountStart + account.length &&
          accountStart < i + m.length;
      if (overlaps) continue;
      final better =
          category == null ||
          i + m.length > categoryStart + category.length ||
          (i + m.length == categoryStart + category.length &&
              i < categoryStart);
      if (better) {
        category = m;
        categoryStart = i;
      }
    }

    final removed = <int>{
      if (account != null)
        for (var k = 0; k < account.length; k++) accountStart + k,
      if (category != null)
        for (var k = 0; k < category.length; k++) categoryStart + k,
    };
    final rest = [
      for (var i = 0; i < tokens.length; i++)
        if (!removed.contains(i)) tokens[i],
    ];

    final amountAt = _lastNumeric(rest);
    double? amount;
    if (amountAt >= 0) {
      amount = parseAmount(rest[amountAt]);
      rest.removeAt(amountAt);
    }

    final highlights = <LineHighlight>[
      if (account != null)
        LineHighlight(
          start: spans[accountStart].$1,
          end: spans[accountStart + account.length - 1].$2,
          kind: HighlightKind.account,
          id: account.id,
        ),
      if (category != null)
        LineHighlight(
          start: spans[categoryStart].$1,
          end: spans[categoryStart + category.length - 1].$2,
          kind: HighlightKind.category,
          id: category.id,
        ),
    ]..sort((a, b) => a.start.compareTo(b.start));

    return EntryLine(
      isIncome: isIncome,
      description: rest.join(' '),
      amount: amount,
      accountId: account?.id,
      categoryId: category?.id,
      issues: [if (amount == null) LineIssue.noPrice],
      highlights: highlights,
    );
  }

  _Match? _matchCategoryAt(
    List<String> tokens,
    int i,
    List<CategoryAlias> categories,
    bool isIncome,
  ) {
    if (i >= tokens.length) return null;
    _Match? best;
    for (final c in categories) {
      if (!c.matchesType(isIncome)) continue;
      final words = c.nameWords;
      if (i + words.length <= tokens.length) {
        var all = true;
        for (var k = 0; k < words.length; k++) {
          if (tokens[i + k].toLowerCase() != words[k]) {
            all = false;
            break;
          }
        }
        if (all && (best == null || words.length > best.length)) {
          best = _Match(c.id, words.length);
        }
      }
      if (c.uniqueWords.contains(tokens[i].toLowerCase()) &&
          (best == null || best.length < 1)) {
        best = _Match(c.id, 1);
      }
    }
    return best;
  }

  int _lastNumeric(List<String> tokens) {
    for (var i = tokens.length - 1; i >= 0; i--) {
      if (_numeric.hasMatch(tokens[i].toLowerCase())) return i;
    }
    return -1;
  }

  List<LineIssue> _ordered(List<LineIssue> issues) =>
      [...issues]..sort((a, b) => a.index.compareTo(b.index));

  _Match? _matchAt(List<String> tokens, int i, List<AccountAlias> accounts) {
    if (i >= tokens.length) return null;
    _Match? best;
    for (final a in accounts) {
      final words = a.nameWords;
      if (i + words.length <= tokens.length) {
        var all = true;
        for (var k = 0; k < words.length; k++) {
          if (tokens[i + k].toLowerCase() != words[k]) {
            all = false;
            break;
          }
        }
        if (all && (best == null || words.length > best.length)) {
          best = _Match(a.id, words.length);
        }
      }
      if (a.uniqueWords.contains(tokens[i].toLowerCase()) &&
          (best == null || best.length < 1)) {
        best = _Match(a.id, 1);
      }
    }
    return best;
  }
}

class _Match {
  const _Match(this.id, this.length);

  final int id;
  final int length;
}
