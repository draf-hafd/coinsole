import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';
import 'package:coinsole/features/chart/application/services/chart_math.dart';
import 'package:coinsole/features/chart/domain/models/chart_data.dart';
import 'package:coinsole/features/chart/presentation/states/chart_state.dart';

const double chartPlotHeight = 96;
const double chartYAxisWidth = 36;
const double chartXAxisHeight = 22;
const double chartXLabelWidth = 26;
const double _topPad = 6;

const _highlightFill = Color(0xFF322F29);
const _highlightLine = Color(0xFF5B5133);

class ChartPlot extends StatelessWidget {
  const ChartPlot({
    super.key,
    required this.data,
    required this.view,
    required this.selected,
    required this.onSelect,
  });

  final ChartData data;
  final ChartView view;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final ticks = chartAxisTicks(data.maxValue);
    final maxY = ticks.last;
    final count = data.labels.length;
    return SizedBox(
      height: _topPad + chartPlotHeight + chartXAxisHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: chartYAxisWidth,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < ticks.length; i++)
                  Positioned(
                    left: 0,
                    top: _topPad + (1 - ticks[i] / maxY) * chartPlotHeight - 7,
                    child: Text(
                      ticks[i] == 0
                          ? '0'
                          : CurrencyFormatter.compactBare(ticks[i]),
                      key: ValueKey('chart-y-label-$i'),
                      maxLines: 1,
                      softWrap: false,
                      style: AppTextStyles.meta,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final slot = width / count;
                final every = chartLabelEvery(count, width, chartXLabelWidth);
                void pick(double dx) {
                  final index = chartBucketAt(dx, 0, width, count);
                  if (index != null) onSelect(index);
                }

                return GestureDetector(
                  key: const ValueKey('chart-plot'),
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => pick(d.localPosition.dx),
                  onHorizontalDragUpdate: (d) => pick(d.localPosition.dx),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        top: _topPad,
                        width: width,
                        height: chartPlotHeight,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                key: const ValueKey('chart-highlight'),
                                painter: ChartHighlightPainter(
                                  selected: selected,
                                  count: count,
                                  bar: view == ChartView.bar,
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: view == ChartView.line
                                  ? _line(maxY, count, ticks[1])
                                  : _bars(maxY, count, ticks[1], slot),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: _topPad + chartPlotHeight + 6,
                        width: width,
                        child: Row(
                          children: [
                            for (var i = 0; i < count; i++)
                              SizedBox(
                                width: slot,
                                child: i % every == 0
                                    ? Text(
                                        data.labels[i],
                                        key: ValueKey('chart-x-label-$i'),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        softWrap: false,
                                        overflow: TextOverflow.visible,
                                        style: AppTextStyles.meta.copyWith(
                                          color: i == selected
                                              ? AppColors.primary
                                              : AppColors.textMuted,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  FlGridData _grid(double step) => FlGridData(
    show: true,
    drawVerticalLine: false,
    horizontalInterval: step,
    getDrawingHorizontalLine: (_) =>
        const FlLine(color: AppColors.surfaceVariant, strokeWidth: 1),
  );

  static final _border = FlBorderData(
    show: true,
    border: const Border(
      top: BorderSide(color: AppColors.surfaceVariant),
      bottom: BorderSide(color: AppColors.surfaceVariant),
    ),
  );

  static const _noTitles = FlTitlesData(show: false);

  Widget _line(double maxY, int count, double step) {
    LineChartBarData bar(List<double> values, Color color) => LineChartBarData(
      spots: [
        for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i]),
      ],
      isCurved: false,
      color: color,
      barWidth: 2,
      isStrokeCapRound: false,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, _, _, _) => spot.x.round() == selected
            ? FlDotSquarePainter(
                color: color,
                size: 9,
                strokeColor: AppColors.textPrimary,
                strokeWidth: 1.5,
              )
            : FlDotSquarePainter(
                color: color,
                size: 5,
                strokeColor: color,
                strokeWidth: 0,
              ),
      ),
    );

    return LineChart(
      duration: Duration.zero,
      LineChartData(
        minX: -0.5,
        maxX: count - 0.5,
        minY: 0,
        maxY: maxY,
        clipData: const FlClipData.none(),
        gridData: _grid(step),
        borderData: _border,
        titlesData: _noTitles,
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          bar(data.income, AppColors.income),
          bar(data.expense, AppColors.expense),
        ],
      ),
    );
  }

  Widget _bars(double maxY, int count, double step, double slot) {
    final rodWidth = ((slot * 0.6 - 2) / 2).clamp(2.0, 18.0);
    BarChartRodData rod(double v, Color c) => BarChartRodData(
      toY: v,
      color: c,
      width: rodWidth,
      borderRadius: BorderRadius.zero,
    );
    return BarChart(
      duration: Duration.zero,
      BarChartData(
        minY: 0,
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        gridData: _grid(step),
        borderData: _border,
        titlesData: _noTitles,
        barTouchData: BarTouchData(enabled: false),
        barGroups: [
          for (var i = 0; i < count; i++)
            BarChartGroupData(
              x: i,
              barsSpace: 2,
              barRods: [
                rod(data.income[i], AppColors.income),
                rod(data.expense[i], AppColors.expense),
              ],
            ),
        ],
      ),
    );
  }
}

class ChartHighlightPainter extends CustomPainter {
  const ChartHighlightPainter({
    required this.selected,
    required this.count,
    required this.bar,
  });

  final int selected;
  final int count;
  final bool bar;

  @override
  void paint(Canvas canvas, Size size) {
    if (count <= 0 || selected < 0 || selected >= count) return;
    final slot = size.width / count;
    final center = slot * (selected + 0.5);
    if (bar) {
      final rect = Rect.fromCenter(
        center: Offset(center, size.height / 2),
        width: slot * 0.76,
        height: size.height,
      );
      canvas.drawRect(rect, Paint()..color = _highlightFill);
      canvas.drawRect(
        rect.deflate(0.5),
        Paint()
          ..color = _highlightLine
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    } else {
      canvas.drawRect(
        Rect.fromLTWH(center - 0.5, 0, 1, size.height),
        Paint()..color = _highlightLine,
      );
    }
  }

  @override
  bool shouldRepaint(ChartHighlightPainter old) =>
      old.selected != selected || old.count != count || old.bar != bar;
}
