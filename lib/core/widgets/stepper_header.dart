import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Indicador de progreso visual: tres barras + etiquetas Datos · Cálculo · Resultado.
class StepperHeader extends StatelessWidget {
  const StepperHeader({
    super.key,
    required this.currentStep,
    this.steps = const <String>['Datos', 'Cálculo', 'Resultado'],
  });

  final int currentStep;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: List<Widget>.generate(steps.length, (int i) {
            final bool done = i <= currentStep;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: i == steps.length - 1 ? 0 : 6),
                height: 4,
                decoration: BoxDecoration(
                  color: done ? AppColors.primary : AppColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: steps
              .map(
                (String s) => Text(
                  s.toUpperCase(),
                  style: AppTextStyles.hint.copyWith(
                    color: AppColors.muted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
