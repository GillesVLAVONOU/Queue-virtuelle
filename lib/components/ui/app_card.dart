import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

/// Niveau d'élévation de la carte
enum AppCardElevation { flat, low, medium }

/// Carte réutilisable premium avec ombres douces
class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final double? borderRadius;
  final AppCardElevation elevation;
  final Border? border;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.backgroundColor,
    this.borderRadius,
    this.elevation = AppCardElevation.low,
    this.border,
  });

  BorderRadius get _borderRadius =>
      BorderRadius.circular(borderRadius ?? AppConstants.radiusL);

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.card,
          borderRadius: _borderRadius,
          border: border,
          boxShadow: switch (elevation) {
            AppCardElevation.flat => null,
            AppCardElevation.low => AppColors.shadowElevation1,
            AppCardElevation.medium => AppColors.shadowElevation2,
          },
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: _borderRadius,
          child: InkWell(
            onTap: onTap,
            borderRadius: _borderRadius,
            splashFactory: InkSparkle.splashFactory,
            child: Padding(
              padding:
                  padding ?? const EdgeInsets.all(AppConstants.paddingM),
              child: child,
            ),
          ),
        ),
      );
}
