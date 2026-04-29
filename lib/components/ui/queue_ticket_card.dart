import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/time_formatter.dart';
import '../../features/queue/domain/queue_ticket.dart';
import 'queue_status_badge.dart';

/// Carte premium d'affichage d'un ticket de file d'attente.
class QueueTicketCard extends StatelessWidget {
  final QueueTicket ticket;
  final VoidCallback? onTap;
  final bool showPosition;

  const QueueTicketCard({
    super.key,
    required this.ticket,
    this.onTap,
    this.showPosition = true,
  });

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          boxShadow: AppColors.shadowElevation2,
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
              child: Column(
                children: [
                  _buildHeader(context),
                  if (ticket.status.isActive) ...[
                    const SizedBox(height: AppConstants.space12),
                    _buildDetails(context),
                  ],
                ],
              ),
            ),
          ),
        ),
      );

  Widget _buildHeader(BuildContext context) => Row(
        children: [
          Container(
            width: 70,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: Text(
              ticket.ticketNumber,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
            ),
          ),
          const SizedBox(width: AppConstants.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.companyName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppConstants.space2),
                Text(
                  '${ticket.queueName} · ${TimeFormatter.formatDateTime(ticket.createdAt)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.space8),
          QueueStatusBadge(status: ticket.status),
        ],
      );

  Widget _buildDetails(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: AppConstants.space12,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: Row(
          children: [
            if (showPosition)
              Expanded(
                child: _buildInfoItem(
                  context,
                  icon: Icons.people_outline_rounded,
                  label: AppStrings.position,
                  value: ticket.isUserTurn
                      ? AppStrings.yourTurnExclaim
                      : '${ticket.position}',
                  valueColor: ticket.isUserTurn
                      ? AppColors.success
                      : AppColors.textPrimary,
                ),
              ),
            if (showPosition)
              Container(
                height: 32,
                width: 1,
                color: AppColors.border,
              ),
            Expanded(
              child: _buildInfoItem(
                context,
                icon: Icons.schedule_rounded,
                label: AppStrings.waitLabel,
                value: ticket.isUserTurn
                    ? AppStrings.now
                    : TimeFormatter.formatMinutes(ticket.estimatedMinutes),
                valueColor: ticket.isUserTurn
                    ? AppColors.success
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );

  Widget _buildInfoItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) =>
      Column(
        children: [
          Icon(icon, size: 18, color: AppColors.textTertiary),
          const SizedBox(height: AppConstants.space4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                ),
          ),
          const SizedBox(height: AppConstants.space2),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      );
}
