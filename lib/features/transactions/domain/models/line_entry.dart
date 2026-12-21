enum LineIssue {
  invalidDate,
  noPrice,
  needDestination,
  sameAccount,
  needAccount,
  needCategory,
}

class AccountAlias {
  const AccountAlias({
    required this.id,
    required this.normalizedName,
    this.uniqueWords = const {},
  });

  final int id;
  final String normalizedName;
  final Set<String> uniqueWords;

  List<String> get nameWords => normalizedName.split(' ');
}

enum HighlightKind { account, category }

class LineHighlight {
  const LineHighlight({
    required this.start,
    required this.end,
    required this.kind,
    required this.id,
  });

  final int start;
  final int end;
  final HighlightKind kind;
  final int id;

  @override
  bool operator ==(Object other) =>
      other is LineHighlight &&
      other.start == start &&
      other.end == end &&
      other.kind == kind &&
      other.id == id;

  @override
  int get hashCode => Object.hash(start, end, kind, id);

  @override
  String toString() => 'LineHighlight($kind#$id $start-$end)';
}

sealed class ParsedLine {
  const ParsedLine({this.issues = const [], this.highlights = const []});

  final List<LineIssue> issues;
  final List<LineHighlight> highlights;
}

class BlankLine extends ParsedLine {
  const BlankLine();
}

class DateLine extends ParsedLine {
  const DateLine({this.date, super.issues});

  final DateTime? date;
}

class EntryLine extends ParsedLine {
  const EntryLine({
    required this.isIncome,
    required this.description,
    this.amount,
    this.accountId,
    this.categoryId,
    super.issues,
    super.highlights,
  });

  final bool isIncome;
  final String description;
  final double? amount;
  final int? accountId;
  final int? categoryId;

  String get type => isIncome ? 'income' : 'expense';
}

class TransferLine extends ParsedLine {
  const TransferLine({
    required this.fromAccountId,
    this.toAccountId,
    this.amount,
    this.fee = 0,
    this.description = '',
    super.issues,
    super.highlights,
  });

  final int fromAccountId;
  final int? toAccountId;
  final double? amount;
  final double fee;
  final String description;
}

class ResolvedLine {
  const ResolvedLine({
    required this.index,
    required this.parsed,
    required this.date,
    this.accountId,
    this.categoryId,
    this.categorySuggested = false,
    this.issue,
  });

  final int index;
  final ParsedLine parsed;
  final DateTime date;
  final int? accountId;
  final int? categoryId;
  final bool categorySuggested;
  final LineIssue? issue;

  bool get isCounted => parsed is EntryLine || parsed is TransferLine;
  bool get isTransfer => parsed is TransferLine;
  bool get isReady => isCounted && issue == null;
}

class EntryToSave {
  const EntryToSave({
    required this.date,
    required this.type,
    required this.amount,
    required this.accountId,
    this.categoryId,
    this.toAccountId,
    this.fee = 0,
    this.description,
  });

  final String date;
  final String type;
  final double amount;
  final int accountId;
  final int? categoryId;
  final int? toAccountId;
  final double fee;
  final String? description;

  bool get isTransfer => type == 'transfer';
}

class ResolvedSession {
  const ResolvedSession({
    required this.lines,
    required this.readyCount,
    required this.fixCount,
    required this.net,
  });

  final List<ResolvedLine> lines;
  final int readyCount;
  final int fixCount;
  final double net;

  List<ResolvedLine> get pendingLines => [
    for (final l in lines)
      if (l.isCounted && !l.isReady) l,
  ];

  List<EntryToSave> get entriesToSave => [
    for (final l in lines)
      if (l.isReady) _toSave(l),
  ];

  static EntryToSave _toSave(ResolvedLine l) {
    final date = formatLineDate(l.date);
    final parsed = l.parsed;
    if (parsed is TransferLine) {
      return EntryToSave(
        date: date,
        type: 'transfer',
        amount: parsed.amount!,
        accountId: parsed.fromAccountId,
        toAccountId: parsed.toAccountId,
        fee: parsed.fee,
        description: parsed.description.isEmpty ? null : parsed.description,
      );
    }
    final entry = parsed as EntryLine;
    return EntryToSave(
      date: date,
      type: entry.type,
      amount: entry.amount!,
      accountId: l.accountId!,
      categoryId: l.categoryId,
      description: entry.description.isEmpty ? null : entry.description,
    );
  }
}

class LineSaveResult {
  const LineSaveResult({
    required this.saved,
    required this.remaining,
    this.failureMessage,
  });

  final int saved;
  final List<ResolvedLine> remaining;
  final String? failureMessage;

  bool get isFailure => failureMessage != null;
}

String formatLineDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
