import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/formula_chip.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/segmented_selector.dart';
import '../../../core/widgets/stepper_header.dart';
import '../application/settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.embedded = false});

  /// Si es embebido (caso bottom-nav), evita el botón Regresar.
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SettingsState s = ref.watch(settingsControllerProvider);
    final SettingsController c = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: <Widget>[
            PageHeader(
              title: 'Ajustes',
              formula: 'Personalización · Accesibilidad',
              onBack: embedded
                  ? () {}
                  : () => Navigator.of(context).maybePop(),
            ),
            StepperHeader(currentStep: 2),
            const SizedBox(height: 14),

            // Tamaño de texto
            AppCard(
              title: 'Tamaño de texto',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SegmentedSelector<TextSizeLevel>(
                    value: s.textSize,
                    onChanged: c.setTextSize,
                    options: const <SegmentedOption<TextSizeLevel>>[
                      SegmentedOption<TextSizeLevel>(
                        value: TextSizeLevel.normal,
                        label: 'Normal',
                      ),
                      SegmentedOption<TextSizeLevel>(
                        value: TextSizeLevel.large,
                        label: 'Grande',
                      ),
                      SegmentedOption<TextSizeLevel>(
                        value: TextSizeLevel.extra,
                        label: 'Extra',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Aumenta la legibilidad en campo. Afecta a toda la app.',
                    style: AppTextStyles.hint,
                  ),
                ],
              ),
            ),

            // Modo de visualización
            AppCard(
              title: 'Modo de visualización',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SegmentedSelector<bool>(
                    value: s.highContrast,
                    onChanged: c.setHighContrast,
                    options: const <SegmentedOption<bool>>[
                      SegmentedOption<bool>(value: false, label: 'Normal'),
                      SegmentedOption<bool>(value: true, label: 'Alto contraste'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: s.highContrast
                            ? AppColors.borderStrong
                            : AppColors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'VISTA PREVIA',
                          style: AppTextStyles.eyebrow.copyWith(fontSize: 10),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '0.0021 m³/s',
                          style: AppTextStyles.h3.copyWith(
                            color: s.highContrast
                                ? Colors.black
                                : AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Unidades
            AppCard(
              title: 'Unidades',
              child: SegmentedSelector<UnitSystem>(
                value: s.unitSystem,
                onChanged: c.setUnitSystem,
                options: const <SegmentedOption<UnitSystem>>[
                  SegmentedOption<UnitSystem>(
                    value: UnitSystem.si,
                    label: 'SI (m, m³/s)',
                  ),
                  SegmentedOption<UnitSystem>(
                    value: UnitSystem.us,
                    label: 'US (ft, cfs)',
                  ),
                ],
              ),
            ),

            // Precisión
            AppCard(
              title: 'Precisión numérica',
              titleTrailing: FormulaChip('${s.precision} decimales'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SliderTheme(
                    data: const SliderThemeData(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.surface2,
                      thumbColor: Colors.white,
                      overlayColor: Color(0x332F56FF),
                      trackHeight: 6,
                      thumbShape:
                          RoundSliderThumbShape(enabledThumbRadius: 9),
                    ),
                    child: Slider(
                      value: s.precision.toDouble(),
                      min: 2,
                      max: 6,
                      divisions: 4,
                      onChanged: (double v) => c.setPrecision(v.toInt()),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        for (int i = 2; i <= 6; i++)
                          Text(
                            '$i',
                            style: AppTextStyles.hint.copyWith(
                              color: AppColors.muted,
                              fontWeight: i == s.precision
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ej. ${NumberFmt.fixed(0.002145, s.precision)} m³/s',
                    style: AppTextStyles.hint,
                  ),
                ],
              ),
            ),

            // Sobre
            AppCard(
              title: 'Sobre',
              child: Column(
                children: <Widget>[
                  _AboutRow(label: 'Versión', value: AppConstants.appVersion),
                  _AboutRow(
                    label: 'Última sync',
                    value: s.lastSyncIso == null
                        ? '—'
                        : DateFormat('dd MMM yyyy', 'es')
                            .format(DateTime.parse(s.lastSyncIso!)),
                  ),
                  _AboutRow(
                    label: 'Cálculos guardados',
                    value: '${s.savedCalculations}',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 6),
            AppButton(
              label: 'Guardar preferencias',
              icon: Icons.check_rounded,
              style: AppButtonStyle.success,
              expand: true,
              onPressed: () async {
                await c.save();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Preferencias guardadas'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
            ),
            if (!embedded) ...<Widget>[
              const SizedBox(height: 8),
              AppButton(
                label: 'Regresar',
                icon: Icons.arrow_back_rounded,
                style: AppButtonStyle.dangerGhost,
                expand: true,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: AppTextStyles.label),
          Text(value, style: AppTextStyles.valueSmall),
        ],
      ),
    );
  }
}
