import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../features/queue/domain/queue_ticket.dart';

/// Badge premium affichant le statut d'un ticket.
class QueueStatusBadge extends StatelessWidget {
  final TicketStatus status;
  final bool showIcon;

  const QueueStatusBadge({
    super.key,
    required this.status,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.space8,
          vertical: AppConstants.space4,
        ),
        decoration: BoxDecoration(
          color: _statusColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showIcon) ...[
              Icon(_statusIcon, size: 12, color: _statusColor),
              const SizedBox(width: AppConstants.space4),
            ],
            Text(
              _statusLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: _statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
            ),
          ],
        ),
      );

  Color get _statusColor => switch (status) {
        TicketStatus.waiting => AppColors.statusWaiting,
        TicketStatus.called => AppColors.statusInProgress,
        TicketStatus.done => AppColors.statusCompleted,
        TicketStatus.cancelled => AppColors.statusCancelled,
      };

  IconData get _statusIcon => switch (status) {
        TicketStatus.waiting => Icons.schedule_rounded,
        TicketStatus.called => Icons.campaign_rounded,
        TicketStatus.done => Icons.check_circle_rounded,
        TicketStatus.cancelled => Icons.cancel_rounded,
      };

  String get _statusLabel => switch (status) {
        TicketStatus.waiting => AppStrings.statusWaiting,
        TicketStatus.called => AppStrings.statusInProgress,
        TicketStatus.done => AppStrings.statusCompleted,
        TicketStatus.cancelled => AppStrings.statusCancelled,
      };
}
