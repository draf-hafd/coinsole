import 'package:coinsole/features/transactions/domain/models/line_entry.dart';

const String captureHintTransfer =
    'Tap > to transfer · prefix - for normal expense';
const String captureHintCategory = 'Tap category to pick · or type its name';
const String captureHintAccount = 'Tap account to pick · or type its name';

String? captureHintFor(ResolvedLine? resolved, String text) {
  if (resolved == null) return null;
  final parsed = resolved.parsed;
  if (parsed is TransferLine &&
      parsed.toAccountId == null &&
      parsed.amount == null &&
      parsed.description.isEmpty &&
      !text.contains('>')) {
    return captureHintTransfer;
  }
  if (!resolved.isCounted) return null;
  return switch (resolved.issue) {
    LineIssue.needCategory => captureHintCategory,
    LineIssue.needAccount => captureHintAccount,
    _ => null,
  };
}
