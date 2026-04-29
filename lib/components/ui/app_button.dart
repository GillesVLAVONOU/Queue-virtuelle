import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

/// Variantes disponibles pour le bouton
enum AppButtonVariant { primary, secondary, outlined, text, danger }

/// Tailles du bouton
enum AppButtonSize { medium, large }

/// Bouton réutilisable premium de l'application
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool isExpanded;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isExpanded = true,
  });

  double get _height => switch (size) {
        AppButtonSize.medium => AppConstants.buttonHeight,
        AppButtonSize.large => AppConstants.buttonHeightLarge,
      };

  @override
  Widget build(BuildContext context) {
    final Widget child = _buildChild(context);

    final Widget button = switch (variant) {
      AppButtonVariant.primary => _buildPrimary(child),
      AppButtonVariant.secondary => _buildSecondary(child),
      AppButtonVariant.outlined => _buildOutlined(child),
      AppButtonVariant.text => _buildText(child),
      AppButtonVariant.danger => _buildDanger(child),
    };

    if (!isExpanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }

  Widget _buildPrimary(Widget child) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          boxShadow: onPressed != null && !isLoading
              ? AppColors.primaryButtonShadow
              : null,
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: Size(0, _height),
          ),
          child: child,
        ),
      );

  Widget _buildSecondary(Widget child) => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: AppColors.onPrimary,
          minimumSize: Size(0, _height),
        ),
        child: child,
      );

  Widget _buildOutlined(Widget child) => OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(0, _height),
        ),
        child: child,
      );

  Widget _buildText(Widget child) => TextButton(
        onPressed: isLoading ? null : onPressed,
        style: TextButton.styleFrom(
          minimumSize: Size(0, _height),
        ),
        child: child,
      );

  Widget _buildDanger(Widget child) => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          foregroundColor: AppColors.onPrimary,
          minimumSize: Size(0, _height),
        ),
        child: child,
      );

  Widget _buildChild(BuildContext context) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: variant == AppButtonVariant.outlined ||
                  variant == AppButtonVariant.text
              ? AppColors.primary
              : AppColors.onPrimary,
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppConstants.iconM),
          const SizedBox(width: AppConstants.space8),
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      );
    }

    return Text(label);
  }
}
