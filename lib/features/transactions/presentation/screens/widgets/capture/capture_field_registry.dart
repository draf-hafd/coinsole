import 'package:flutter/widgets.dart';

const String captureGuard = ' ';

class CaptureFieldRegistry {
  final Map<int, TextEditingController> _fields = {};

  void register(int id, TextEditingController controller) =>
      _fields[id] = controller;

  void unregister(int id, TextEditingController controller) {
    if (_fields[id] == controller) _fields.remove(id);
  }

  ({int start, int end}) selectionOf(int id, int textLength) {
    final c = _fields[id];
    if (c == null) return (start: textLength, end: textLength);
    final sel = c.selection;
    if (!sel.isValid) return (start: textLength, end: textLength);
    int fix(int o) => (o - 1).clamp(0, textLength);
    final a = fix(sel.start);
    final b = fix(sel.end);
    return (start: a, end: b < a ? a : b);
  }

  void moveCursor(int id, int cursor) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _fields[id];
      if (c == null) return;
      final offset = (cursor + 1).clamp(1, c.text.length);
      c.selection = TextSelection.collapsed(offset: offset);
    });
  }
}
