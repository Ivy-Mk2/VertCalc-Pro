import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../home/presentation/widgets/module_card.dart';

/// Pantalla intermedia accesible desde la pestaña "Cálculo" del bottom nav.
/// Muestra los tres tipos de vertedero como atajos.
class CalculationHubScreen extends StatelessWidget {
  const CalculationHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        children: <Widget>[
          Text('Módulo de cálculo'.toUpperCase(), style: AppTextStyles.eyebrow),
          const SizedBox(height: 8),
          Text(
            'Elige el tipo de vertedero',
            style: AppTextStyles.h2,
          ),
          const SizedBox(height: 4),
          Text(
            'Cada módulo aplica la fórmula específica y permite resolver Q o H.',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 16),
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
                const Icon(Icons.lightbulb_outline_rounded,
                    size: 18, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'El sistema de unidades y la precisión se controlan desde Ajustes y se aplican en todos los módulos.',
                    style: AppTextStyles.bodySmall.copyWith(fontSize: 12.5),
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
