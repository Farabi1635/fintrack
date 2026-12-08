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
    final rect = Offset.zero & s;
    c.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(134 * u)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
        ).createShader(rect),
    );
    c.drawCircle(
      Offset(256 * u, 256 * u),
      150 * u,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22 * u
        ..color = C.sage,
    );
    final line = Path()
      ..moveTo(146 * u, 336 * u)
      ..lineTo(222 * u, 258 * u)
      ..lineTo(272 * u, 304 * u)
      ..lineTo(350 * u, 206 * u);
    c.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 34 * u
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
    final head = Path()
      ..moveTo(387 * u, 159 * u)
      ..lineTo(324 * u, 185 * u)
      ..lineTo(377 * u, 227 * u)
      ..close();
    c.drawPath(head, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
