import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'widgets/module_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: <Widget>[
          const _HeroBanner(),
          const SizedBox(height: 18),
          Text('Módulos'.toUpperCase(), style: AppTextStyles.eyebrow),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.95,
            children: <Widget>[
              ModuleCard(
                title: 'Rectangular',
                subtitle: 'Con/sin contracciones',
                thumbnail: const RectangularThumb(),
                onTap: () => context.go('/calculation/rectangular'),
              ),
              ModuleCard(
                title: 'Triangular',
                subtitle: 'Ángulo θ variable',
                thumbnail: const TriangularThumb(),
                onTap: () => context.go('/calculation/triangular'),
              ),
              ModuleCard(
                title: 'Trapezoidal',
                subtitle: 'Cipolletti',
                thumbnail: const TrapezoidalThumb(),
                onTap: () => context.go('/calculation/trapezoidal'),
              ),
              ModuleCard(
                title: 'Curva H vs Q',
                subtitle: 'Ajuste e interpolación',
                thumbnail: const CurveThumb(),
                onTap: () => context.go('/curve'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(Icons.info_outline_rounded,
                    size: 18, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: AppTextStyles.bodySmall.copyWith(fontSize: 12.5),
                      children: <InlineSpan>[
                        TextSpan(
                          text: 'Consejo. ',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                        const TextSpan(
                          text:
                              'Ingresa la carga H en metros. Los coeficientes se estiman automáticamente cuando corresponde.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const RadialGradient(
          center: Alignment.topLeft,
          radius: 1.4,
          colors: <Color>[
            AppColors.heroFrom,
            AppColors.heroVia,
            AppColors.heroTo,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[Colors.white, Color(0xFFC7D1FF)],
                  ),
                ),
                child: const Center(
                  child: Text(
                    'V',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'VERTCALC PRO',
                style: AppTextStyles.tab.copyWith(
                  color: const Color(0xFFCFD8FF),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Cálculo hidráulico, simple.',
            style: AppTextStyles.h2.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 22,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Caudal, carga y curvas H–Q para vertederos rectangulares, triangulares y trapezoidales.',
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
