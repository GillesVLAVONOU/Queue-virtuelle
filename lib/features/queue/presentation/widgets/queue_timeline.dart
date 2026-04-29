import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/queue_ticket.dart';

class _TimelineStep {
  final String label;
  final IconData icon;
  final bool isCompleted;
  final bool isActive;

  const _TimelineStep({
    required this.label,
    required this.icon,
    required this.isCompleted,
    required this.isActive,
  });
}

/// Timeline verticale montrant l'avancement dans la file.
class QueueTimeline extends StatelessWidget {
  final QueueTicket ticket;

  const QueueTimeline({
    super.key,
    required this.ticket,
  });

  @override
  Widget build(BuildContext context) {
    final List<_TimelineStep> steps = _buildSteps();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.trackingProgress,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.paddingM),
          ...List.generate(steps.length, (final index) {
            final _TimelineStep step = steps[index];
            final bool isLast = index == steps.length - 1;
            return _buildTimelineItem(context, step, isLast);
          }),
        ],
      ),
    );
  }

  List<_TimelineStep> _buildSteps() {
    final bool isWaiting = ticket.status == TicketStatus.waiting;
    final bool isCalled = ticket.status == TicketStatus.called;
    final bool isDone = ticket.status == TicketStatus.done;
    final bool isCancelled = ticket.status == TicketStatus.cancelled;

    final bool approaching =
        isWaiting && ticket.peopleAhead <= 2 && ticket.peopleAhead > 0;

    return [
      _TimelineStep(
        label: AppStrings.trackingStepWaiting,
        icon: Icons.access_time_rounded,
        isCompleted: approaching || isCalled || isDone || isCancelled,
        isActive: isWaiting && !approaching,
      ),
      _TimelineStep(
        label: AppStrings.trackingStepApproaching,
        icon: Icons.notifications_active_rounded,
        isCompleted: isCalled || isDone,
        isActive: approaching,
      ),
      _TimelineStep(
        label: AppStrings.trackingStepServing,
        icon: Icons.campaign_rounded,
        isCompleted: isDone,
        isActive: isCalled,
      ),
      _TimelineStep(
        label: isCancelled
            ? AppStrings.statusCancelled
            : AppStrings.trackingStepDone,
        icon: isCancelled
            ? Icons.cancel_rounded
            : Icons.check_circle_rounded,
        isCompleted: false,
        isActive: isDone || isCancelled,
      ),
    ];
  }

  Widget _buildTimelineItem(
    BuildContext context,
    _TimelineStep step,
    bool isLast,
  ) {
    final Color dotColor = step.isCompleted
        ? AppColors.success
        : step.isActive
            ? AppColors.primary
            : AppColors.border;

    final Color textColor = step.isCompleted || step.isActive
        ? AppColors.textPrimary
        : AppColors.textTertiary;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: dotColor.withValues(alpha: step.isActive ? 0.15 : 1.0),
                    shape: BoxShape.circle,
                    border: step.isActive
                        ? Border.all(color: dotColor, width: 2.5)
                        : null,
                  ),
                  child: Icon(
                    step.icon,
                    size: 14,
                    color: step.isCompleted
                        ? AppColors.onPrimary
                        : step.isActive
                            ? dotColor
                            : AppColors.textTertiary,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: step.isCompleted
                          ? AppColors.success
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.paddingS),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: isLast ? 0 : AppConstants.paddingM,
              ),
              child: Text(
                step.label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: textColor,
                      fontWeight: step.isActive
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
