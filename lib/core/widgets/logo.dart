import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FintrackMark extends StatelessWidget {
  final double size;
  const FintrackMark({super.key, this.size = 96});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _MarkPainter());
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final u = s.width / 512;
    c.drawRRect(RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(134 * u)), Paint()..color = C.forest);
    void bar(double x, double y, double h, Color col) => c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x * u, y * u, 72 * u, h * u), Radius.circular(20 * u)), Paint()..color = col);
    bar(113, 277, 102, C.mint);
    bar(221, 215, 164, C.sage);
    bar(329, 143, 236, Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
