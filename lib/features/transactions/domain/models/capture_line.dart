class CaptureLine {
  const CaptureLine({required this.id, this.text = ''});

  final int id;
  final String text;

  CaptureLine copyWith({String? text}) =>
      CaptureLine(id: id, text: text ?? this.text);
}
