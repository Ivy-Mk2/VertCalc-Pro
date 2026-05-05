import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/result_card.dart';
import '../application/report_service.dart';
import '../domain/report_model.dart';

/// Pantalla de reporte de un cálculo. Pensada para usarse como ruta o como
/// `showModalBottomSheet`. La acción de "Compartir" copia el texto plano para
/// dejar preparada la exportación posterior a PDF.
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, required this.report});

  final ReportModel report;

  @override
  Widget build(BuildContext context) {
    final ReportService service = const ReportService();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reporte'),
        titleTextStyle: AppTextStyles.h3,
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          AppCard(
            title: 'Cálculo',
            child: _MetaList(
              items: <MapEntry<String, String>>[
                MapEntry('Tipo', report.calculationType),
                MapEntry('Fecha', service.formattedDate(report)),
                MapEntry('Unidades', report.unitSystem),
                MapEntry('Precisión', '${report.precision} decimales'),
              ],
            ),
          ),
          AppCard(
            title: 'Fórmula utilizada',
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(report.formula, style: AppTextStyles.formula.copyWith(
                color: AppColors.ink,
                fontSize: 13,
              )),
            ),
          ),
          AppCard(
            title: 'Datos ingresados',
            child: _MetaList(items: report.inputs),
          ),
          ResultCard(
            label: report.resultLabel,
            value: report.resultValue,
            unit: report.resultUnit,
            breakdown: report.breakdown
                .map((MapEntry<String, String> e) => ResultBreakdown(e.key, e.value))
                .toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  label: 'Copiar texto',
                  icon: Icons.copy_rounded,
                  style: AppButtonStyle.ghost,
                  expand: true,
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: service.toPlainText(report)),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Reporte copiado al portapapeles'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  label: 'Cerrar',
                  icon: Icons.check_rounded,
                  style: AppButtonStyle.success,
                  expand: true,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaList extends StatelessWidget {
  const _MetaList({required this.items});
  final List<MapEntry<String, String>> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items
          .map(
            (MapEntry<String, String> e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      e.key,
                      style: AppTextStyles.label,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      e.value,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
