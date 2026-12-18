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
    final base = double.tryParse(t.replaceAll(',', '.'));
    if (base != null) {
      value = base < 1000
          ? (base * 1000).roundToDouble()
          : base.roundToDouble();
    }
  }
  if (value == null || value <= 0) return null;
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

class LineEntryParser {
  const LineEntryParser();

  ParsedLine parse(
    String line, {
    required DateTime today,
    required List<AccountAlias> accounts,
  }) {
    final tokens = line
        .replaceAll('>', ' > ')
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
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
      } else {
        tokens[0] = first.substring(1);
      }
    }

    if (!forced) {
      final head = _matchAt(tokens, 0, accounts);
      if (head != null) return _parseTransfer(tokens, head, accounts);
    }
    return _parseEntry(tokens, isIncome, accounts);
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
    _Match from,
    List<AccountAlias> accounts,
  ) {
    var i = from.length;
    int? to;
    var hasArrow = false;
    if (i < tokens.length && tokens[i] == '>') {
      hasArrow = true;
      final dest = _matchAt(tokens, i + 1, accounts);
      if (dest != null) {
        to = dest.id;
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
    );
  }

  ParsedLine _parseEntry(
    List<String> tokens,
    bool isIncome,
    List<AccountAlias> accounts,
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

    final rest = [...tokens];
    if (account != null) {
      rest.removeRange(accountStart, accountStart + account.length);
    }

    final amountAt = _lastNumeric(rest);
    double? amount;
    if (amountAt >= 0) {
      amount = parseAmount(rest[amountAt]);
      rest.removeAt(amountAt);
    }

    return EntryLine(
      isIncome: isIncome,
      description: rest.join(' '),
      amount: amount,
      accountId: account?.id,
      issues: [if (amount == null) LineIssue.noPrice],
    );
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
