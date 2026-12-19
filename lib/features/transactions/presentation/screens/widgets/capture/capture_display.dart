import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';

String _two(int n) => n.toString().padLeft(2, '0');

String shortDate(DateTime d) => '${_two(d.day)}/${_two(d.month)}';

const _months = [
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

String longDate(DateTime d) =>
    '${d.day} ${_months[d.month - 1]} \'${_two(d.year % 100)}';

String captureSubtitle(
  ResolvedSession session, {
  required bool hadPartialSave,
}) {
  final counted = [
    for (final l in session.lines)
      if (l.isCounted) l.date,
  ];
  final tail = hadPartialSave
      ? '${session.fixCount} LEFT'
      : '${counted.length} ${counted.length == 1 ? 'LINE' : 'LINES'}';
  if (counted.isEmpty) return hadPartialSave ? tail : 'TODAY · $tail';
  final sorted = [...counted]..sort();
  final first = shortDate(sorted.first);
  final last = shortDate(sorted.last);
  final range = first == last ? first : '$first – $last';
  return '$range · $tail';
}

String formatNet(double net) {
  if (net == 0) return '0 net';
  final digits = CurrencyFormatter.input(net.abs());
  return '${net > 0 ? '+' : '-'}$digits net';
}

String statusWord(LineIssue issue) => switch (issue) {
  LineIssue.invalidDate => 'invalid date',
  LineIssue.noPrice => 'no amount',
  LineIssue.needDestination => 'needs target',
  LineIssue.sameAccount => 'same account',
  LineIssue.needAccount => 'needs account',
  LineIssue.needCategory => 'pick cat',
};

String warningWord(LineIssue issue) => issue == LineIssue.needCategory
    ? 'NEEDS CATEGORY'
    : statusWord(issue).toUpperCase();

class PreviewRow {
  const PreviewRow({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.ready,
  });

  final String title;
  final String subtitle;
  final String amount;
  final bool ready;
}

String _capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

List<PreviewRow> buildPreviewRows(
  ResolvedSession session, {
  required List<AccountModel> accounts,
  required List<CategoryModel> categories,
}) {
  String accountName(int? id) {
    for (final a in accounts) {
      if (a.id == id) return a.name;
    }
    return '—';
  }

  final rows = <PreviewRow>[];
  for (final line in session.lines) {
    final parsed = line.parsed;
    final date = shortDate(line.date);
    if (parsed is TransferLine && parsed.amount != null) {
      rows.add(
        PreviewRow(
          title:
              '${accountName(parsed.fromAccountId)} → '
              '${accountName(parsed.toAccountId)} · $date',
          subtitle: line.issue == null
              ? 'Account transfer'
              : '! ${warningWord(line.issue!)}',
          amount: '→ ${CurrencyFormatter.input(parsed.amount!)}',
          ready: line.issue == null,
        ),
      );
      if (line.issue == null && parsed.fee > 0) {
        rows.add(
          PreviewRow(
            title: 'Admin fee · $date',
            subtitle: 'Admin Fee · ${accountName(parsed.fromAccountId)}',
            amount: '-${CurrencyFormatter.input(parsed.fee)}',
            ready: true,
          ),
        );
      }
    } else if (parsed is EntryLine && parsed.amount != null) {
      String? categoryName;
      for (final c in categories) {
        if (c.id == line.categoryId) categoryName = c.name;
      }
      final account = accountName(line.accountId);
      final title = parsed.description.isEmpty
          ? (categoryName ?? 'Entry')
          : _capitalize(parsed.description);
      rows.add(
        PreviewRow(
          title: '$title · $date',
          subtitle: line.issue == null
              ? '${categoryName ?? '—'} · $account'
              : (line.accountId == null
                    ? '! ${warningWord(line.issue!)}'
                    : '! ${warningWord(line.issue!)} · $account'),
          amount:
              '${parsed.isIncome ? '+' : '-'}'
              '${CurrencyFormatter.input(parsed.amount!)}',
          ready: line.issue == null,
        ),
      );
    }
  }
  return rows;
}
