import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Input numérico de la app: label arriba, campo con sufijo (unidad).
/// Soporta validación, hint y modo de sólo lectura con apariencia "auto".
class AppInput extends StatelessWidget {
  const AppInput({
    super.key,
    required this.label,
    this.controller,
    this.suffix,
    this.hint,
    this.helper,
    this.validator,
    this.inputFormatters,
    this.keyboardType = const TextInputType.numberWithOptions(decimal: true),
    this.readOnly = false,
    this.computed = false,
    this.value,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? suffix;
  final String? hint;
  final String? helper;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType keyboardType;
  final bool readOnly;
  /// Si es `true`, se pinta como un campo "auto-calculado" (azul punteado).
  final bool computed;
  /// Si se pasa, se muestra ese texto en lugar del controller (para campos
  /// `computed` o `readOnly`).
  final String? value;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final Color fillColor = computed ? AppColors.primary50 : AppColors.surface2;
    final Color textColor = computed ? AppColors.primary600 : AppColors.ink;

    final InputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: computed
          ? const BorderSide(color: AppColors.primary100, width: 1.2)
          : BorderSide.none,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2),
          child: Text(label, style: AppTextStyles.label),
        ),
        TextFormField(
          controller: controller,
          initialValue: controller == null ? value : null,
          readOnly: readOnly || computed,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          onChanged: onChanged,
          style: AppTextStyles.body.copyWith(color: textColor),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: fillColor,
            border: border,
            enabledBorder: border,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
            ),
            suffixIcon: suffix == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          suffix!,
                          style: AppTextStyles.hint.copyWith(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
            suffixIconConstraints:
                const BoxConstraints(minHeight: 0, minWidth: 0),
          ),
        ),
        if (helper != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 2),
            child: Text(helper!, style: AppTextStyles.hint),
          ),
      ],
    );
  }
}
