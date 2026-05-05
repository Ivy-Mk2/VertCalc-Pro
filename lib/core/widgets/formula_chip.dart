import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Chip pequeño en monoespaciada para mostrar fórmulas o ecuaciones ajustadas.
class FormulaChip extends StatelessWidget {
  const FormulaChip(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.primary100),
      ),
      child: Text(
        text,
        style: AppTextStyles.formula.copyWith(
          color: AppColors.primary600,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
