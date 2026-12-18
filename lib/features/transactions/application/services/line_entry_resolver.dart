import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/domain/system_category.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_parser.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';

String suggestionKey(String description, String type) =>
    '${normalizeLineText(description)}|$type';

class ResolveContext {
  const ResolveContext({
    required this.today,
    required this.accounts,
    required this.categories,
    this.startDate,
    this.lastAccountId,
    this.suggestedCategoryIds = const {},
    this.userCategoryByLine = const {},
    this.userAccountByLine = const {},
    this.autoDefaults = true,
  });

  final DateTime today;
  final DateTime? startDate;
  final List<AccountAlias> accounts;
  final List<CategoryModel> categories;
  final int? lastAccountId;
  final Map<String, int> suggestedCategoryIds;
  final Map<int, int> userCategoryByLine;
  final Map<int, int> userAccountByLine;
  final bool autoDefaults;
}

class LineEntryResolver {
  const LineEntryResolver();

  static List<({String key, String type})> suggestionRequests(
    Iterable<ParsedLine> lines,
  ) {
    final seen = <String>{};
    final requests = <({String key, String type})>[];
    for (final line in lines) {
      if (line is! EntryLine) continue;
      final key = normalizeLineText(line.description);
      if (key.isEmpty) continue;
      if (seen.add('$key|${line.type}')) {
        requests.add((key: key, type: line.type));
      }
    }
    return requests;
  }

  ResolvedSession resolve(List<ParsedLine> lines, ResolveContext ctx) {
    final base = ctx.startDate ?? ctx.today;
    var date = DateTime(base.year, base.month, base.day);
    final activeIds = {for (final a in ctx.accounts) a.id};
    final fallbackId = ctx.autoDefaults
        ? _fallbackAccount(ctx, activeIds)
        : null;
    int? previousAccount;

    final resolved = <ResolvedLine>[];
    var ready = 0;
    var fix = 0;
    var net = 0.0;

    for (var i = 0; i < lines.length; i++) {
      final parsed = lines[i];
      switch (parsed) {
        case BlankLine():
          resolved.add(ResolvedLine(index: i, parsed: parsed, date: date));
        case DateLine():
          if (parsed.date != null) date = parsed.date!;
          resolved.add(
            ResolvedLine(
              index: i,
              parsed: parsed,
              date: date,
              issue: parsed.issues.isEmpty ? null : parsed.issues.first,
            ),
          );
        case TransferLine():
          final issue = parsed.issues.isEmpty ? null : parsed.issues.first;
          resolved.add(
            ResolvedLine(
              index: i,
              parsed: parsed,
              date: date,
              accountId: parsed.fromAccountId,
              issue: issue,
            ),
          );
          if (issue == null) {
            ready++;
            net -= parsed.fee;
          } else {
            fix++;
          }
        case EntryLine():
          final accountId =
              ctx.userAccountByLine[i] ??
              parsed.accountId ??
              (ctx.autoDefaults ? previousAccount : null) ??
              fallbackId;
          if (accountId != null) previousAccount = accountId;

          final category = _category(parsed, i, ctx);
          LineIssue? issue = parsed.issues.isEmpty ? null : parsed.issues.first;
          issue ??= accountId == null ? LineIssue.needAccount : null;
          issue ??= category.id == null ? LineIssue.needCategory : null;

          resolved.add(
            ResolvedLine(
              index: i,
              parsed: parsed,
              date: date,
              accountId: accountId,
              categoryId: category.id,
              categorySuggested: category.suggested,
              issue: issue,
            ),
          );
          if (issue == null) {
            ready++;
          } else {
            fix++;
          }
          final counts =
              parsed.amount != null &&
              (issue == null ||
                  issue == LineIssue.needCategory ||
                  (!ctx.autoDefaults && issue == LineIssue.needAccount));
          if (counts) net += parsed.isIncome ? parsed.amount! : -parsed.amount!;
      }
    }

    return ResolvedSession(
      lines: resolved,
      readyCount: ready,
      fixCount: fix,
      net: net,
    );
  }

  int? _fallbackAccount(ResolveContext ctx, Set<int> activeIds) {
    final last = ctx.lastAccountId;
    if (last != null && activeIds.contains(last)) return last;
    return ctx.accounts.isEmpty ? null : ctx.accounts.first.id;
  }

  ({int? id, bool suggested}) _category(
    EntryLine entry,
    int index,
    ResolveContext ctx,
  ) {
    final chosen = ctx.userCategoryByLine[index];
    if (chosen != null) return (id: chosen, suggested: false);
    final typed = entry.categoryId;
    if (typed != null) return (id: typed, suggested: false);
    if (!ctx.autoDefaults) return (id: null, suggested: false);

    final key = suggestionKey(entry.description, entry.type);
    final suggestedId = ctx.suggestedCategoryIds[key];
    if (suggestedId == null) return (id: null, suggested: false);
    for (final c in ctx.categories) {
      if (c.id != suggestedId) continue;
      if (isSystemCategory(c)) break;
      final matches = c.type == 'both' || c.type == entry.type;
      if (matches) return (id: c.id, suggested: true);
    }
    return (id: null, suggested: false);
  }
}
