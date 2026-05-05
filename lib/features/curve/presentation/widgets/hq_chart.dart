import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/curve_fit_service.dart';
import '../../domain/curve_point.dart';

/// Gráfica H–Q con ejes, grilla, puntos como círculos y curva ajustada.
/// Renderiza con CustomPainter para evitar dependencias pesadas.
class HQChart extends StatelessWidget {
  const HQChart({
    super.key,
    required this.points,
    required this.fit,
  });

  final List<CurvePoint> points;
  final PowerFit? fit;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFAFBFF), Color(0xFFF3F5FB)],
        ),
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: CustomPaint(
        painter: _HQChartPainter(points: points, fit: fit),
        size: Size.infinite,
      ),
    );
  }
}

class _HQChartPainter extends CustomPainter {
  _HQChartPainter({required this.points, required this.fit});

  final List<CurvePoint> points;
  final PowerFit? fit;

  @override
  void paint(Canvas canvas, Size size) {
    const double leftPad = 36;
    const double topPad = 14;
    const double rightPad = 8;
    const double bottomPad = 24;

    final Rect plot = Rect.fromLTRB(
      leftPad,
      topPad,
      size.width - rightPad,
      size.height - bottomPad,
    );

    if (points.isEmpty) {
      _drawAxes(canvas, plot, hMax: 1, qMax: 1);
      _drawAxisLabels(canvas, plot);
      _drawEmptyHint(canvas, plot);
      return;
    }
    // _drawAxisLabels recibe la rect (los rangos solo son informativos),
    // así que el caso "con puntos" se dibuja al final con el eje ya escalado.


    final double hMax = points.map((CurvePoint p) => p.h).reduce(math.max);
    final double qMax = points.map((CurvePoint p) => p.q).reduce(math.max);
    final double hMaxNice = _niceCeil(hMax);
    final double qMaxNice = _niceCeil(qMax);

    _drawAxes(canvas, plot, hMax: hMaxNice, qMax: qMaxNice);

    Offset toPx(double h, double q) {
      final double x = plot.left + (h / hMaxNice) * plot.width;
      final double y = plot.bottom - (q / qMaxNice) * plot.height;
      return Offset(x, y);
    }

    // Curva ajustada
    if (fit != null) {
      final Paint line = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      final Path path = Path();
      const int steps = 80;
      for (int i = 0; i <= steps; i++) {
        final double h = (i / steps) * hMaxNice;
        final double q = h <= 0 ? 0 : fit!.q(h);
        final Offset px = toPx(h, q.clamp(0, qMaxNice).toDouble());
        if (i == 0) {
          path.moveTo(px.dx, px.dy);
        } else {
          path.lineTo(px.dx, px.dy);
        }
      }
      canvas.drawPath(path, line);
    }

    // Puntos
    final Paint stroke = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final Paint fill = Paint()..color = Colors.white;
    for (final CurvePoint p in points) {
      final Offset px = toPx(p.h, p.q);
      canvas.drawCircle(px, 5, fill);
      canvas.drawCircle(px, 5, stroke);
    }

    _drawAxisLabels(canvas, plot);
  }

  void _drawAxes(Canvas canvas, Rect plot,
      {required double hMax, required double qMax}) {
    final Paint grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    const int rows = 4;
    for (int i = 0; i <= rows; i++) {
      final double y = plot.top + (i / rows) * plot.height;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
    }
    final Paint axis = Paint()
      ..color = AppColors.borderStrong
      ..strokeWidth = 1.4;
    canvas.drawLine(plot.bottomLeft, plot.bottomRight, axis);
    canvas.drawLine(plot.topLeft, plot.bottomLeft, axis);

    // Tick labels en Y
    for (int i = 0; i <= rows; i++) {
      final double v = qMax * (1 - i / rows);
      final double y = plot.top + (i / rows) * plot.height;
      _drawText(
        canvas,
        v.toStringAsFixed(_decimalsForRange(qMax)),
        Offset(plot.left - 6, y - 5),
        AppColors.muted2,
        size: 9,
        align: TextAlign.right,
        boxWidth: 30,
      );
    }
  }

  void _drawAxisLabels(Canvas canvas, Rect plot) {
    _drawText(
      canvas,
      'Q (m³/s)',
      Offset(plot.left + 4, plot.top - 12),
      AppColors.muted,
      size: 10,
      bold: true,
    );
    _drawText(
      canvas,
      'H (m)',
      Offset(plot.right - 36, plot.bottom + 6),
      AppColors.muted,
      size: 10,
      bold: true,
    );
  }

  void _drawEmptyHint(Canvas canvas, Rect plot) {
    _drawText(
      canvas,
      'Agrega al menos 2 puntos',
      Offset(plot.center.dx - 80, plot.center.dy - 6),
      AppColors.muted2,
      size: 11,
      boxWidth: 160,
      align: TextAlign.center,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset pos,
    Color color, {
    double size = 10,
    bool bold = false,
    TextAlign align = TextAlign.left,
    double? boxWidth,
  }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
    );
    tp.layout(maxWidth: boxWidth ?? double.infinity);
    final double dx = align == TextAlign.right
        ? pos.dx - tp.width
        : align == TextAlign.center && boxWidth != null
            ? pos.dx + (boxWidth - tp.width) / 2
            : pos.dx;
    tp.paint(canvas, Offset(dx, pos.dy));
  }

  double _niceCeil(double v) {
    if (v <= 0) return 1;
    final double exp = math.pow(10, v.abs().floorToDouble().toString().length - 1).toDouble();
    final double step = exp == 0 ? 1 : exp / 10;
    final double approx = (v / step).ceilToDouble() * step;
    return approx == 0 ? v : approx;
  }

  int _decimalsForRange(double v) {
    if (v >= 100) return 0;
    if (v >= 1) return 2;
    if (v >= 0.1) return 3;
    if (v >= 0.01) return 4;
    return 5;
  }

  @override
  bool shouldRepaint(covariant _HQChartPainter old) =>
      old.points != points || old.fit != fit;
}
