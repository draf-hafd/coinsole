/// Ringkasan siap tampil untuk tiap sel grid perintah (urutan = urutan tab).
class BentoStats {
  const BentoStats({
    required this.home,
    required this.history,
    required this.chart,
    required this.settings,
  });

  const BentoStats.empty()
    : home = '--',
      history = '--',
      chart = '--',
      settings = 'accounts · pin';

  final String home;
  final String history;
  final String chart;
  final String settings;

  List<String> get all => [home, history, chart, settings];
}
