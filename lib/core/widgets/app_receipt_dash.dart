import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';

class AppReceiptDash extends StatelessWidget {
  const AppReceiptDash({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      key: ValueKey('receipt-dash'),
      height: 1,
      width: double.infinity,
      child: CustomPaint(painter: _DashPainter()),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.receiptDash
      ..isAntiAlias = false;
    for (var x = 0.0; x < size.width; x += 8) {
      final w = size.width - x < 4 ? size.width - x : 4.0;
      canvas.drawRect(Rect.fromLTWH(x, 0, w, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}
