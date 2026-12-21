
enum CaptureToken { plus, minus, arrow, adm, thousand, million }

typedef TokenResult = ({String text, int cursor});

TokenResult applyToken(
  String text,
  int selectionStart,
  int selectionEnd,
  CaptureToken token,
) {
  final start = selectionStart.clamp(0, text.length);
  final end = selectionEnd.clamp(start, text.length);

  if (token == CaptureToken.plus || token == CaptureToken.minus) {
    final mark = token == CaptureToken.plus ? '+' : '-';
    final lead = text.length - text.trimLeft().length;
    final body = text.substring(lead);
    if (body.startsWith('+') || body.startsWith('-')) {
      final next = text.replaceRange(lead, lead + 1, mark);
      return (text: next, cursor: start);
    }
    final shifted = start > lead ? start - lead : 0;
    return (text: '$mark $body', cursor: shifted + 2);
  }

  final insert = switch (token) {
    CaptureToken.arrow => '>',
    CaptureToken.adm => 'adm',
    CaptureToken.thousand => 'k',
    CaptureToken.million => 'jt',
    _ => '',
  };
  final spaced = token == CaptureToken.arrow || token == CaptureToken.adm;
  final before = text.substring(0, start);
  final needsSpace =
      spaced && before.isNotEmpty && !RegExp(r'\s$').hasMatch(before);
  final piece = needsSpace ? ' $insert' : insert;
  final next = '$before$piece${text.substring(end)}';
  return (text: next, cursor: before.length + piece.length);
}


TokenResult applyPick(
  String text,
  int selectionStart,
  int selectionEnd,
  String word, {
  ({int start, int end})? replace,
}) {
  if (replace != null) {
    final s = replace.start.clamp(0, text.length);
    final e = replace.end.clamp(s, text.length);
    final next = text.replaceRange(s, e, word);
    return (text: next, cursor: s + word.length);
  }
  final start = selectionStart.clamp(0, text.length);
  final end = selectionEnd.clamp(start, text.length);
  final before = text.substring(0, start);
  final after = text.substring(end);
  final lead = before.isNotEmpty && !RegExp(r'\s$').hasMatch(before) ? ' ' : '';
  final tail = after.isNotEmpty && !RegExp(r'^\s').hasMatch(after) ? ' ' : '';
  final next = '$before$lead$word$tail$after';
  return (text: next, cursor: before.length + lead.length + word.length + tail.length);
}
