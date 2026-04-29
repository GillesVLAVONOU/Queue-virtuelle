import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../components/ui/app_button.dart';
import '../../../../components/ui/empty_state_widget.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/time_formatter.dart';
import '../../../history/domain/history_item.dart';
import '../../../history/presentation/providers/history_provider.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../domain/queue_ticket.dart';
import '../providers/queue_provider.dart';
import '../widgets/live_indicator.dart';
import '../widgets/queue_info_row.dart';
import '../widgets/queue_position_indicator.dart';
import '../widgets/queue_timeline.dart';

/// Écran de suivi en temps réel de la position dans la file.
class QueueTrackingScreen extends ConsumerWidget {
  const QueueTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final QueueState state = ref.watch(queueProvider);
    final QueueTicket? ticket = state.activeTicket;

    return Scaffold(
      appBar: _buildAppBar(context, ref, ticket, state),
      body: ticket == null
          ? EmptyStateWidget(
              icon: Icons.confirmation_number_outlined,
              title: AppStrings.homeNoActiveTicket,
              subtitle: AppStrings.trackingEmptySubtitle,
              actionLabel: AppStrings.homeTakeTicket,
              onAction: () => context.push('/take-ticket'),
            )
          : RefreshIndicator(
              onRefresh: () =>
                  ref.read(queueProvider.notifier).refreshPosition(),
              color: AppColors.primary,
              child: _TrackingBody(ticket: ticket, state: state),
            ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    WidgetRef ref,
    QueueTicket? ticket,
    QueueState state,
  ) =>
      AppBar(
        title: const Text(AppStrings.trackingTitle),
        actions: [
          if (ticket != null && ticket.status == TicketStatus.waiting) ...[
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: LiveIndicator(),
            ),
            IconButton(
              onPressed: state.isRefreshing
                  ? null
                  : () =>
                      ref.read(queueProvider.notifier).refreshPosition(),
              icon: state.isRefreshing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded),
            ),
          ],
        ],
      );
}

class _TrackingBody extends StatelessWidget {
  final QueueTicket ticket;
  final QueueState state;

  const _TrackingBody({
    required this.ticket,
    required this.state,
  });

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.paddingM,
          AppConstants.paddingS,
          AppConstants.paddingM,
          AppConstants.paddingXL,
        ),
        children: [
          _buildTicketBanner(context),
          const SizedBox(height: AppConstants.paddingL),
          _buildPositionSection(context),
          const SizedBox(height: AppConstants.paddingL),
          if (ticket.isUserTurn)
            _buildYourTurnSection(context)
          else
            _buildEstimatedTimeSection(context),
          const SizedBox(height: AppConstants.paddingL),
          _buildDetailsCard(context),
          const SizedBox(height: AppConstants.paddingL),
          QueueTimeline(ticket: ticket),
          const SizedBox(height: AppConstants.paddingL),
          _buildActions(context),
        ],
      );

  Widget _buildTicketBanner(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingL,
          vertical: AppConstants.paddingL + 4,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: ticket.isUserTurn
                ? [AppColors.success, const Color(0xFF43A047)]
                : [AppColors.primary, AppColors.primaryLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppConstants.radiusXL),
          boxShadow: [
            BoxShadow(
              color: (ticket.isUserTurn ? AppColors.success : AppColors.primary)
                  .withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              ticket.ticketNumber,
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 44,
                    letterSpacing: 2,
                  ),
            ),
            const SizedBox(height: AppConstants.paddingXS),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingM,
                vertical: AppConstants.paddingXS,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppConstants.radiusXL),
              ),
              child: Text(
                '${ticket.companyName} · ${ticket.queueName}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.onPrimary,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );

  Widget _buildPositionSection(BuildContext context) => Center(
        child: QueuePositionIndicator(
          position: ticket.isUserTurn ? 0 : ticket.position,
          progress: ticket.progressRatio,
          isUserTurn: ticket.isUserTurn,
          size: 190,
        ),
      );

  Widget _buildYourTurnSection(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.paddingL),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(
            color: AppColors.success.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.celebration_rounded,
              color: AppColors.success,
              size: 36,
            ),
            const SizedBox(height: AppConstants.paddingS),
            Text(
              AppStrings.trackingYourTurn,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppConstants.paddingS),
            Text(
              AppStrings.trackingYourTurnSubtitle,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );

  Widget _buildEstimatedTimeSection(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.paddingL),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildTimeColumn(
                context,
                icon: Icons.format_list_numbered_rounded,
                value: '${ticket.position}',
                label: AppStrings.trackingPosition,
              ),
            ),
            Container(
              height: 48,
              width: 1,
              color: AppColors.divider,
            ),
            Expanded(
              child: _buildTimeColumn(
                context,
                icon: Icons.people_outline_rounded,
                value: '${ticket.peopleAhead}',
                label: AppStrings.trackingPeopleBefore,
              ),
            ),
            Container(
              height: 48,
              width: 1,
              color: AppColors.divider,
            ),
            Expanded(
              child: _buildTimeColumn(
                context,
                icon: Icons.schedule_rounded,
                value: TimeFormatter.formatMinutes(
                  ticket.estimatedMinutes,
                ),
                label: AppStrings.trackingEstimatedTime,
              ),
            ),
          ],
        ),
      );

  Widget _buildTimeColumn(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
  }) =>
      Column(
        children: [
          Icon(icon, size: 24, color: AppColors.textSecondary),
          const SizedBox(height: AppConstants.paddingS),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      );

  Widget _buildDetailsCard(BuildContext context) => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          children: [
            QueueInfoRow(
              icon: Icons.confirmation_number_outlined,
              label: AppStrings.ticketNumber,
              value: ticket.ticketNumber,
              highlighted: true,
            ),
            const Divider(height: 1),
            QueueInfoRow(
              icon: Icons.domain_rounded,
              label: AppStrings.trackingCompany,
              value: ticket.companyName,
            ),
            const Divider(height: 1),
            QueueInfoRow(
              icon: Icons.store_rounded,
              label: AppStrings.trackingQueue,
              value: ticket.queueName,
            ),
            const Divider(height: 1),
            QueueInfoRow(
              icon: Icons.flag_rounded,
              label: AppStrings.trackingPriority,
              value: ticket.priorityLevel.label,
            ),
            const Divider(height: 1),
            QueueInfoRow(
              icon: Icons.info_outline_rounded,
              label: AppStrings.trackingStatus,
              value: _statusLabel(ticket.status),
            ),
            const Divider(height: 1),
            QueueInfoRow(
              icon: Icons.schedule_rounded,
              label: AppStrings.trackingCreatedAt,
              value: TimeFormatter.formatTime(ticket.createdAt),
            ),
            const Divider(height: 1),
            QueueInfoRow(
              icon: Icons.timer_outlined,
              label: AppStrings.trackingElapsed,
              value: TimeFormatter.formatMinutes(
                ticket.elapsedTime.inMinutes,
              ),
              valueColor: AppColors.textSecondary,
            ),
          ],
        ),
      );

  Widget _buildActions(BuildContext context) => Consumer(
        builder: (final context, final ref, final child) {
          if (ticket.isUserTurn) {
            return Column(
              children: [
                AppButton(
                  label: AppStrings.trackingComplete,
                  variant: AppButtonVariant.secondary,
                  icon: Icons.check_rounded,
                  isLoading: state.isLoading,
                  onPressed: () async {
                    _completeAndArchive(ref);
                    if (context.mounted) {
                      context.go('/');
                    }
                  },
                ),
                const SizedBox(height: AppConstants.paddingS),
                AppButton(
                  label: AppStrings.trackingCancel,
                  variant: AppButtonVariant.text,
                  icon: Icons.close_rounded,
                  isLoading: state.isLoading,
                  onPressed: () => _showCancelDialog(context, ref),
                ),
              ],
            );
          }

          return AppButton(
            label: AppStrings.trackingCancel,
            variant: AppButtonVariant.outlined,
            icon: Icons.close_rounded,
            isLoading: state.isLoading,
            onPressed: () => _showCancelDialog(context, ref),
          );
        },
      );

  void _completeAndArchive(WidgetRef ref) {
    final QueueTicket? currentTicket = ref.read(queueProvider).activeTicket;
    if (currentTicket != null) {
      ref.read(historyProvider.notifier).addItem(
            HistoryItem(
              ticket: currentTicket.copyWith(
                status: TicketStatus.done,
                completedAt: DateTime.now(),
              ),
              actualWaitDuration: currentTicket.elapsedTime,
            ),
          );
      ref.read(profileProvider.notifier).incrementTicketCount();
    }
    ref.read(queueProvider.notifier).completeActiveTicket();
  }

  void _cancelAndArchive(WidgetRef ref) {
    final QueueTicket? currentTicket = ref.read(queueProvider).activeTicket;
    if (currentTicket != null) {
      ref.read(historyProvider.notifier).addItem(
            HistoryItem(
              ticket: currentTicket.copyWith(
                status: TicketStatus.cancelled,
                completedAt: DateTime.now(),
              ),
              actualWaitDuration: currentTicket.elapsedTime,
            ),
          );
    }
    ref.read(queueProvider.notifier).cancelActiveTicket();
  }

  void _showCancelDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: AppColors.warning,
              size: 28,
            ),
            SizedBox(width: AppConstants.paddingS),
            Text(AppStrings.trackingCancel),
          ],
        ),
        content: const Text(AppStrings.trackingCancelConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _cancelAndArchive(ref);
              context.go('/');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.onPrimary,
            ),
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );
  }

  String _statusLabel(TicketStatus status) => switch (status) {
        TicketStatus.waiting => AppStrings.statusWaiting,
        TicketStatus.called => AppStrings.statusInProgress,
        TicketStatus.done => AppStrings.statusCompleted,
        TicketStatus.cancelled => AppStrings.statusCancelled,
      };
}
