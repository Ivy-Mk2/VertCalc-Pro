import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/result_card.dart';
import '../../../core/widgets/segmented_selector.dart';
import '../../../core/widgets/stepper_header.dart';
import '../../reports/domain/report_model.dart';
import '../../reports/presentation/report_screen.dart';
import '../../settings/application/settings_controller.dart';
import '../domain/calculation_result.dart';
import '../domain/hydraulic_calculator.dart';
import 'widgets/calc_actions_row.dart';
import 'widgets/cipolletti_diagram.dart';

class TrapezoidalScreen extends ConsumerStatefulWidget {
  const TrapezoidalScreen({super.key});

  @override
  ConsumerState<TrapezoidalScreen> createState() => _TrapezoidalScreenState();
}

class _TrapezoidalScreenState extends ConsumerState<TrapezoidalScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _b = TextEditingController(text: '0.030');
  final TextEditingController _h = TextEditingController(text: '0.150');
  final TextEditingController _qIn = TextEditingController();

  CalculationTarget _target = CalculationTarget.flow;
  CalculationResult? _result;

  @override
  void dispose() {
    _b.dispose();
    _h.dispose();
    _qIn.dispose();
    super.dispose();
  }

  void _clear() {
    _b.text = '0.030';
    _h.text = '0.150';
    _qIn.clear();
    setState(() => _result = null);
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;

    final SettingsState s = ref.read(settingsControllerProvider);
    final UnitSystem unit = s.unitSystem;
    final HydraulicCalculator calc = const HydraulicCalculator();

    final double bUser = double.parse(_b.text.replaceAll(',', '.'));
    final double b = UnitConverter.lengthFromUserToSi(bUser, unit);

    HydraulicComputation computation;
    String label;
    String unitText;
    double display;

    if (_target == CalculationTarget.flow) {
      final double hUser = double.parse(_h.text.replaceAll(',', '.'));
      final double h = UnitConverter.lengthFromUserToSi(hUser, unit);
      computation = calc.trapezoidalFlow(b: b, h: h);
      display = UnitConverter.flowFromSiToUser(computation.value, unit);
      label = 'Caudal calculado';
      unitText = unit.flowUnit;
    } else {
      final double qUser = double.parse(_qIn.text.replaceAll(',', '.'));
      final double q = UnitConverter.flowFromUserToSi(qUser, unit);
      computation = calc.trapezoidalHead(b: b, q: q);
      display = UnitConverter.lengthFromSiToUser(computation.value, unit);
      label = 'Carga calculada';
      unitText = unit.lengthUnit;
    }

    setState(() {
      _result = CalculationResult(
        target: _target,
        value: display,
        unit: unitText,
        label: label,
        breakdown: <MapEntry<String, String>>[
          MapEntry(
            'Constante (Cipolletti)',
            NumberFmt.fixed(AppConstants.cipollettiK, 3),
          ),
          MapEntry(
            'b',
            '${NumberFmt.fixed(bUser, s.precision)} ${unit.lengthUnit}',
          ),
          MapEntry(
            'H^(3/2)',
            NumberFmt.fixed(computation.intermediates['H^(3/2)']!, 5),
          ),
        ],
      );
    });
  }

  void _openReport() {
    if (_result == null) return;
    final SettingsState s = ref.read(settingsControllerProvider);
    final int dp = s.precision;
    ref.read(settingsControllerProvider.notifier).incrementSavedCalculations();

    final ReportModel r = ReportModel(
      calculationType: 'Vertedero trapezoidal (Cipolletti)',
      timestamp: DateTime.now(),
      formula: 'Q = 1.859 · b · H^(3/2)',
      inputs: <MapEntry<String, String>>[
        MapEntry('b', '${_b.text} ${s.unitSystem.lengthUnit}'),
        MapEntry('H', '${_h.text} ${s.unitSystem.lengthUnit}'),
        if (_target == CalculationTarget.head)
          MapEntry('Q objetivo', '${_qIn.text} ${s.unitSystem.flowUnit}'),
      ],
      resultLabel: _result!.label,
      resultValue: NumberFmt.fixed(_result!.value, dp),
      resultUnit: _result!.unit,
      breakdown: _result!.breakdown,
      unitSystem: s.unitSystem == UnitSystem.si ? 'SI' : 'US',
      precision: dp,
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => ReportScreen(report: r),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SettingsState s = ref.watch(settingsControllerProvider);
    final String lengthUnit = s.unitSystem.lengthUnit;
    final String flowUnit = s.unitSystem.flowUnit;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: <Widget>[
              PageHeader(
                title: 'Vertedero Trapezoidal',
                formula: 'Q = 1.859 · b · H^(3/2) (Cipolletti)',
                onBack: () => context.go('/'),
              ),
              StepperHeader(currentStep: _result != null ? 2 : 0),
              const SizedBox(height: 14),
              AppCard(
                title: 'Datos de entrada',
                child: Column(
                  children: <Widget>[
                    const CipollettiDiagram(),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: AppInput(
                            label: 'Cresta b',
                            controller: _b,
                            suffix: lengthUnit,
                            validator: (String? v) =>
                                Validators.positiveNumber(v, label: 'b'),
                            inputFormatters: NumberFmt.decimalFormatters(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppInput(
                            label: 'Carga H',
                            controller: _h,
                            suffix: lengthUnit,
                            validator: (String? v) =>
                                Validators.positiveNumber(v, label: 'H'),
                            inputFormatters: NumberFmt.decimalFormatters(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppCard(
                title: '¿Qué deseas calcular?',
                child: Column(
                  children: <Widget>[
                    SegmentedSelector<CalculationTarget>(
                      value: _target,
                      onChanged: (CalculationTarget v) =>
                          setState(() => _target = v),
                      options: const <SegmentedOption<CalculationTarget>>[
                        SegmentedOption<CalculationTarget>(
                          value: CalculationTarget.flow,
                          label: 'Caudal (Q)',
                        ),
                        SegmentedOption<CalculationTarget>(
                          value: CalculationTarget.head,
                          label: 'Carga (H)',
                        ),
                      ],
                    ),
                    if (_target == CalculationTarget.head) ...<Widget>[
                      const SizedBox(height: 12),
                      AppInput(
                        label: 'Caudal Q objetivo',
                        controller: _qIn,
                        suffix: flowUnit,
                        hint: '0.0032',
                        validator: (String? v) =>
                            Validators.positiveNumber(v, label: 'Q'),
                        inputFormatters: NumberFmt.decimalFormatters(),
                      ),
                    ],
                  ],
                ),
              ),
              AppButton(
                label: 'Calcular',
                icon: Icons.grid_view_rounded,
                expand: true,
                onPressed: _calculate,
              ),
              const SizedBox(height: 12),
              if (_result != null)
                ResultCard(
                  label: _result!.label,
                  value: NumberFmt.fixed(_result!.value, s.precision),
                  unit: _result!.unit,
                  breakdown: _result!.breakdown
                      .map((MapEntry<String, String> e) =>
                          ResultBreakdown(e.key, e.value))
                      .toList(),
                ),
              const SizedBox(height: 12),
              CalcActionsRow(
                onClear: _clear,
                onReport: _result == null ? null : _openReport,
                onBack: () => context.go('/'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
