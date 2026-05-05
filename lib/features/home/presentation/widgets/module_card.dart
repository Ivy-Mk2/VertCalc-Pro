import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Tarjeta de módulo en el grid 2×2. Recibe un thumbnail SVG-like (CustomPaint).
class ModuleCard extends StatelessWidget {
  const ModuleCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.thumbnail,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget thumbnail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: thumbnail),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: AppTextStyles.h3.copyWith(fontSize: 14),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTextStyles.hint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mini-diagrama del vertedero rectangular.
class RectangularThumb extends StatelessWidget {
  const RectangularThumb({super.key});
  @override
  Widget build(BuildContext context) =>
      const _Thumb(painter: _RectPainter());
}

/// Mini-diagrama del vertedero triangular (V-notch).
class TriangularThumb extends StatelessWidget {
  const TriangularThumb({super.key});
  @override
  Widget build(BuildContext context) =>
      const _Thumb(painter: _TrianglePainter());
}

/// Mini-diagrama del vertedero trapezoidal (Cipolletti).
class TrapezoidalThumb extends StatelessWidget {
  const TrapezoidalThumb({super.key});
  @override
  Widget build(BuildContext context) =>
      const _Thumb(painter: _TrapezoidPainter());
}

/// Mini-curva H–Q.
class CurveThumb extends StatelessWidget {
  const CurveThumb({super.key});
  @override
  Widget build(BuildContext context) =>
      const _Thumb(painter: _CurvePainter());
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.painter});
  final CustomPainter painter;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: painter,
      size: const Size(80, 36),
    );
  }
}

class _RectPainter extends CustomPainter {
  const _RectPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final Path p = Path()
      ..moveTo(4, size.height * 0.7)
      ..lineTo(size.width * 0.35, size.height * 0.7)
      ..lineTo(size.width * 0.35, size.height * 0.4)
      ..lineTo(size.width * 0.65, size.height * 0.4)
      ..lineTo(size.width * 0.65, size.height * 0.7)
      ..lineTo(size.width - 4, size.height * 0.7);
    canvas.drawPath(p, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TrianglePainter extends CustomPainter {
  const _TrianglePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final Path p = Path()
      ..moveTo(4, size.height * 0.65)
      ..lineTo(size.width * 0.4, size.height * 0.65)
      ..lineTo(size.width * 0.5, size.height * 0.25)
      ..lineTo(size.width * 0.6, size.height * 0.65)
      ..lineTo(size.width - 4, size.height * 0.65);
    canvas.drawPath(p, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TrapezoidPainter extends CustomPainter {
  const _TrapezoidPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final Path p = Path()
      ..moveTo(4, size.height * 0.7)
      ..lineTo(size.width * 0.32, size.height * 0.7)
      ..lineTo(size.width * 0.42, size.height * 0.3)
      ..lineTo(size.width * 0.6, size.height * 0.3)
      ..lineTo(size.width * 0.7, size.height * 0.7)
      ..lineTo(size.width - 4, size.height * 0.7);
    canvas.drawPath(p, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CurvePainter extends CustomPainter {
  const _CurvePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final Path p = Path()
      ..moveTo(4, size.height - 4)
      ..cubicTo(
        size.width * 0.35,
        size.height - 4,
        size.width * 0.5,
        size.height * 0.25,
        size.width - 4,
        4,
      );
    canvas.drawPath(p, stroke);
    final Paint dot = Paint()..color = AppColors.primary;
    final List<Offset> dots = <Offset>[
      Offset(size.width * 0.25, size.height * 0.85),
      Offset(size.width * 0.45, size.height * 0.6),
      Offset(size.width * 0.65, size.height * 0.4),
      Offset(size.width * 0.85, size.height * 0.2),
    ];
    for (final Offset o in dots) {
      canvas.drawCircle(o, 2, dot);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
