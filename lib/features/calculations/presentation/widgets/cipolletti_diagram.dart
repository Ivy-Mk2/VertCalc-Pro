import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Diagrama esquemático del vertedero de Cipolletti (paredes 1:4).
class CipollettiDiagram extends StatelessWidget {
  const CipollettiDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: AspectRatio(
        aspectRatio: 260 / 120,
        child: CustomPaint(painter: _CipollettiPainter()),
      ),
    );
  }
}

class _CipollettiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double baseY = h * 0.78;
    final double topY = h * 0.28;

    // pared trapezoidal
    final Paint stroke = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final Path p = Path()
      ..moveTo(w * 0.04, baseY)
      ..lineTo(w * 0.30, baseY)
      ..lineTo(w * 0.42, topY)
      ..lineTo(w * 0.58, topY)
      ..lineTo(w * 0.70, baseY)
      ..lineTo(w * 0.96, baseY);
    canvas.drawPath(p, stroke);

    // Línea de base discontinua
    final Paint dash = Paint()
      ..color = AppColors.borderStrong
      ..strokeWidth = 1;
    _drawDashedLine(canvas, Offset(w * 0.04, baseY), Offset(w * 0.96, baseY),
        dash, 4, 3);

    // Cresta b
    final Paint crest = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(w * 0.42, topY), Offset(w * 0.58, topY), crest);

    // Línea H punteada vertical
    _drawDashedLine(canvas, Offset(w * 0.34, topY), Offset(w * 0.34, baseY),
        Paint()..color = AppColors.muted2..strokeWidth = 1, 2, 3);

    // Etiquetas
    _drawText(canvas, 'b', Offset(w * 0.5, topY - 14), AppColors.ink2);
    _drawText(canvas, 'H', Offset(w * 0.32, (topY + baseY) / 2 - 6),
        AppColors.ink2);
    _drawText(canvas, '1:4', Offset(w * 0.3, baseY - 22), AppColors.muted);
  }

  void _drawDashedLine(
    Canvas c,
    Offset a,
    Offset b,
    Paint p,
    double dash,
    double gap,
  ) {
    final double total = (b - a).distance;
    final Offset dir = (b - a) / total;
    double covered = 0;
    while (covered < total) {
      final Offset start = a + dir * covered;
      final double end = (covered + dash).clamp(0, total).toDouble();
      final Offset stop = a + dir * end;
      c.drawLine(start, stop, p);
      covered += dash + gap;
    }
  }

  void _drawText(Canvas c, String text, Offset position, Color color) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontFamily: 'monospace',
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, position);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
