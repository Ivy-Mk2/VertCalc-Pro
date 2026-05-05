import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Tarjeta verde de resultado, con valor principal y desglose opcional.
class ResultCard extends StatelessWidget {
  const ResultCard({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    this.breakdown = const <ResultBreakdown>[],
    this.compact = false,
  });

  final String label;
  final String value;
  final String unit;
  final List<ResultBreakdown> breakdown;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFECFAF2), Color(0xFFF8FDFB)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.successBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.hint.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 14),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Flexible(
                child: Text(
                  value,
                  style: compact
                      ? AppTextStyles.valueMedium
                      : AppTextStyles.valueLarge,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                unit,
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink2,
                ),
              ),
            ],
          ),
          if (breakdown.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            const _DashedDivider(),
            const SizedBox(height: 8),
            for (final ResultBreakdown row in breakdown)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        row.label,
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.ink2, fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(row.value, style: AppTextStyles.valueSmall),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class ResultBreakdown {
  const ResultBreakdown(this.label, this.value);
  final String label;
  final String value;
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double dash = 4;
        const double gap = 3;
        final int count = (constraints.maxWidth / (dash + gap)).floor();
        return SizedBox(
          height: 1,
          child: Row(
            mainAxisSize: MainAxisSize.max,
            children: List<Widget>.generate(count, (int _) {
              return Padding(
                padding: const EdgeInsets.only(right: gap),
                child: Container(
                  width: dash,
                  height: 1,
                  color: const Color(0xFFCBE3D6),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
