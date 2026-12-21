/// Batas waktu auto-lock saat aplikasi kembali dari background.
enum AutoLockOption {
  immediately('Immediately', Duration.zero),
  oneMinute('After 1 min', Duration(minutes: 1)),
  fiveMinutes('After 5 min', Duration(minutes: 5)),
  off('Off', null);

  const AutoLockOption(this.label, this.threshold);

  final String label;

  /// Selisih minimum di background yang memicu kunci; `null` = tidak pernah.
  final Duration? threshold;

  static const defaultOption = AutoLockOption.oneMinute;

  /// Nilai tak dikenal atau hilang jatuh ke [defaultOption].
  static AutoLockOption fromName(String? name) => AutoLockOption.values
      .firstWhere((o) => o.name == name, orElse: () => defaultOption);
}

/// Apakah aplikasi harus dikunci saat kembali dari background.
bool shouldLock({
  required AutoLockOption option,
  required DateTime? pausedAt,
  required DateTime now,
}) {
  if (option == AutoLockOption.off) return false;
  if (option == AutoLockOption.immediately) return true;
  if (pausedAt == null) return false;
  return now.difference(pausedAt) >= option.threshold!;
}
