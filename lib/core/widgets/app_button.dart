import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum AppButtonStyle { primary, success, ghost, dangerGhost }

/// Botón consistente con el mockup. Reemplaza ElevatedButton/OutlinedButton
/// para mantener una sola fuente de estilo.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.style = AppButtonStyle.primary,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonStyle style;
  final IconData? icon;
  final bool expand;

  Color get _bg {
    switch (style) {
      case AppButtonStyle.primary:
        return AppColors.primary;
      case AppButtonStyle.success:
        return AppColors.success;
      case AppButtonStyle.ghost:
      case AppButtonStyle.dangerGhost:
        return AppColors.surface;
    }
  }

  Color get _fg {
    switch (style) {
      case AppButtonStyle.primary:
      case AppButtonStyle.success:
        return Colors.white;
      case AppButtonStyle.ghost:
        return AppColors.ink2;
      case AppButtonStyle.dangerGhost:
        return AppColors.danger;
    }
  }

  Color get _border {
    switch (style) {
      case AppButtonStyle.ghost:
      case AppButtonStyle.dangerGhost:
        return AppColors.border;
      default:
        return Colors.transparent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool disabled = onPressed == null;
    final Widget button = Material(
      color: _bg.withValues(alpha: disabled ? 0.5 : 1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 16, color: _fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.button.copyWith(color: _fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
