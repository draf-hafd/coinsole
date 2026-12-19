import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/features/transactions/application/services/spend_heatmap.dart';
import 'package:coinsole/features/transactions/domain/models/spend_heatmap.dart';

const double heatmapGap = 4;
const double heatmapLabelWidth = 22;
const double heatmapMonthZone = 22;
const double heatmapMinCell = 8;
const double heatmapMaxCell = 14;

double heatmapCellSize(double innerWidth) {
  final raw =
      (innerWidth - heatmapLabelWidth - (heatmapWeeks - 1) * heatmapGap) /
      heatmapWeeks;
  return raw.floorToDouble().clamp(heatmapMinCell, heatmapMaxCell);
}

double heatmapGridHeight(double cell) =>
    heatmapRows * cell + (heatmapRows - 1) * heatmapGap;

const List<Color> heatmapLevelColors = [
  AppColors.heatEmpty,
  AppColors.incomeLow,
  AppColors.income,
  AppColors.expenseMid,
  AppColors.expense,
];

class HeatmapPainter extends CustomPainter {
  HeatmapPainter({
    required this.heat,
    required this.activeDate,
    required this.cell,
    required this.start,
    required this.today,
    this.labelStyle = AppTextStyles.micro,
  }) : months = heatmapMonthLabels(start);

  final SpendHeatmap? heat;
  final DateTime? activeDate;
  final double cell;
  final DateTime start;
  final DateTime today;
  final TextStyle labelStyle;
  final Map<int, String> months;

  bool isDrawn(int col, int row) =>
      !heatmapDateOf(start, col, row).isAfter(today);

  Color colorAt(int col, int row) {
    final data = heat;
    if (data == null) return AppColors.surfaceVariant;
    final amount =
        data.daily[heatmapDateKey(heatmapDateOf(start, col, row))] ?? 0;
    return heatmapLevelColors[heatmapLevel(amount, data.average)];
  }

  Rect cellRect(int col, int row) {
    final pitch = cell + heatmapGap;
    return Rect.fromLTWH(
      heatmapLabelWidth + col * pitch,
      heatmapMonthZone + row * pitch,
      cell,
      cell,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var col = 0; col < heatmapWeeks; col++) {
      for (var row = 0; row < heatmapRows; row++) {
        if (!isDrawn(col, row)) continue;
        paint.color = colorAt(col, row);
        canvas.drawRRect(
          RRect.fromRectAndRadius(cellRect(col, row), const Radius.circular(1)),
          paint,
        );
      }
    }

    final active = activeDate;
    if (active != null) {
      final offset = DateTime(
        active.year,
        active.month,
        active.day,
      ).difference(start).inDays;
      if (offset >= 0 && offset < heatmapWeeks * 7) {
        final col = offset ~/ 7;
        final row = offset % 7;
        if (isDrawn(col, row)) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              cellRect(col, row).inflate(2.5),
              const Radius.circular(2),
            ),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = AppColors.textPrimary,
          );
        }
      }
    }

    for (final row in const [0, 2, 4, 6]) {
      final rect = cellRect(0, row);
      _text(canvas, 'MWFS'[row ~/ 2], 0, rect.center.dy);
    }
    for (final entry in months.entries) {
      _text(
        canvas,
        entry.value,
        cellRect(entry.key, 0).left,
        heatmapMonthZone / 2 + 1,
      );
    }
  }

  void _text(Canvas canvas, String text, double x, double centerY) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(x, centerY - painter.height / 2));
  }

  @override
  bool shouldRepaint(HeatmapPainter old) =>
      old.heat != heat ||
      old.activeDate != activeDate ||
      old.cell != cell ||
      old.start != start ||
      old.today != today ||
      old.labelStyle != labelStyle;
}
