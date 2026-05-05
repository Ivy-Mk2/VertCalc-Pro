import 'package:flutter/material.dart';

import '../../../../core/widgets/app_button.dart';

/// Bloque de tres acciones (Limpiar / Reporte / Regresar) reutilizado por
/// los tres módulos de cálculo.
class CalcActionsRow extends StatelessWidget {
  const CalcActionsRow({
    super.key,
    required this.onClear,
    required this.onReport,
    required this.onBack,
  });

  final VoidCallback onClear;
  final VoidCallback? onReport;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: AppButton(
                label: 'Limpiar',
                icon: Icons.backspace_outlined,
                style: AppButtonStyle.ghost,
                expand: true,
                onPressed: onClear,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton(
                label: 'Reporte',
                icon: Icons.description_outlined,
                style: AppButtonStyle.success,
                expand: true,
                onPressed: onReport,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AppButton(
          label: 'Regresar al menú',
          icon: Icons.arrow_back_rounded,
          style: AppButtonStyle.dangerGhost,
          expand: true,
          onPressed: onBack,
        ),
      ],
    );
  }
}
