/// Cara mencatat transaksi baru: layar `new entries` atau sheet form.
enum EntryMode {
  terminal('Terminal'),
  form('Form');

  const EntryMode(this.label);

  final String label;

  /// Nilai tak dikenal atau belum diatur jatuh ke [terminal].
  static EntryMode fromName(String? name) =>
      values.asNameMap()[name] ?? terminal;
}
