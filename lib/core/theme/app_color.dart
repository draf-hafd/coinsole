import 'dart:ui';

class AppColors {
  AppColors._();

  /// Fallback untuk warna kategori/rekening yang null atau tidak valid
  /// (dipakai [fromHex]).
  static const other = Color(0xFF8C8C7B); // warm gray

  // ---- App palette ----
  static const primary = Color(0xFFFFD65A); // gold
  static const secondary = Color(
    0xFFFF9D23,
  ); // orange (masih dipakai forgot_pin_screen)
  static const textDark = Color(0xFF0E0E0F); // tinta di atas emas
  static const income = Color(0xFF2EA043);
  static const expense = Color(0xFFF06464);

  // ── Background ──────────────────────────────────────────────────────────────
  static const Color background = Color(0xFF0E0E0F);
  static const Color surface = Color(0xFF171719);
  static const Color surfaceVariant = Color(0xFF222225);
  static const Color border = Color(0xFF2C2C30);

  // ── Text ────────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF0ECE4);
  static const Color textSecondary = Color(0xFFB0A898);
  static const Color textMuted = Color(0xFF968C82);

  // ── Deep Obsidian tokens ────────────────────────────────────────────────────
  static const Color keyboardTray = Color(0xFF09090A);
  static const Color dotTrack = Color(0xFF34343A);
  static const Color receiptDash = Color(0xFF5C5652);
  static const Color goldBorder = Color(0xFF4A4024);
  static const Color goldBadge = Color(0xFF332B14);

  /// Bingkai panel grid bento.
  static const Color goldFrame = Color(0xFF937D3C);

  /// Border tombol tambah mengambang (`AppFab`).
  static const Color goldDeep = Color(0xFFB8922A);
  static const Color incomeLow = Color(0xFF164A2C);
  static const Color expenseMid = Color(0xFFC94145);
  static const Color dangerBg = Color(0xFF2A1315);
  static const Color dangerBorder = Color(0xFFC84E50);
  static const Color liftedRow = Color(0xFF1E1E22);
  static const Color heatEmpty = Color(0xFF1F1F23);

  /// Parses an API hex color string (e.g. `"#CC7358"`) into a [Color].
  /// Falls back to [AppColors.other] when null or malformed.
  static Color fromHex(String? hex) {
    if (hex == null) return other;
    var value = hex.replaceAll('#', '').trim();
    if (value.length == 6) value = 'FF$value';
    final parsed = int.tryParse(value, radix: 16);
    return parsed == null ? other : Color(parsed);
  }
}
