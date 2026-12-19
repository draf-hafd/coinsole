const int capturePasteMaxLines = 300;

class PasteResult {
  const PasteResult({
    required this.lines,
    required this.cursor,
    this.truncated = false,
  });

  final List<String> lines;
  final int cursor;
  final bool truncated;

  int get focusLine => lines.length - 1;
}

PasteResult splitPaste(String before, String pasted, String after) {
  final segments = [
    for (final s
        in pasted
            .replaceAll('\r\n', '\n')
            .replaceAll('\r', '\n')
            .replaceAll('\t', ' ')
            .split('\n'))
      if (s.trim().isNotEmpty) s,
  ];
  if (segments.isEmpty) {
    return PasteResult(lines: [before + after], cursor: before.length);
  }
  if (segments.length == 1) {
    return PasteResult(
      lines: [before + segments.first + after],
      cursor: before.length + segments.first.length,
    );
  }
  var truncated = false;
  var kept = segments;
  if (kept.length > capturePasteMaxLines) {
    kept = kept.sublist(0, capturePasteMaxLines);
    truncated = true;
  }
  final last = kept.last;
  final glue = after.isNotEmpty && !last.endsWith(' ') && !after.startsWith(' ')
      ? ' '
      : '';
  return PasteResult(
    lines: [
      before + kept.first,
      ...kept.sublist(1, kept.length - 1),
      last + glue + after,
    ],
    cursor: last.length,
    truncated: truncated,
  );
}
