import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/time_formatter.dart';
import '../../domain/queue_service.dart';

/// Carte premium de sélection d'une file.
class ServiceCard extends StatelessWidget {
  final QueueService service;
  final bool isSelected;
  final VoidCallback? onTap;

  const ServiceCard({
    super.key,
    required this.service,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: AppConstants.animationDuration,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: isSelected
              ? service.color.withValues(alpha: 0.05)
              : AppColors.card,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(
            color: isSelected ? service.color : Colors.transparent,
            width: isSelected ? 2 : 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: service.color.withValues(alpha: 0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : AppColors.shadowElevation1,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppConstants.radiusL),
            splashFactory: InkSparkle.splashFactory,
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              child: Row(
                children: [
                  _buildIcon(),
                  const SizedBox(width: AppConstants.space16),
                  Expanded(child: _buildInfo(context)),
                  const SizedBox(width: AppConstants.space12),
                  _buildTrailing(context),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _buildIcon() => AnimatedContainer(
        duration: AppConstants.animationDuration,
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: service.color.withValues(alpha: isSelected ? 0.15 : 0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: Icon(
          service.icon,
          color: service.color,
          size: 26,
        ),
      );

  Widget _buildInfo(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            service.name,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.space4),
          Text(
            service.companyName,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: service.color,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppConstants.space2),
          Text(
            service.description,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );

  Widget _buildTrailing(BuildContext context) => isSelected
      ? Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: service.color,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: 18,
          ),
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${service.currentQueueLength}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: service.color,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(
              '~${TimeFormatter.formatMinutes(service.totalEstimatedWait)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        );
}
