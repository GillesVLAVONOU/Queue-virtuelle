import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/time_formatter.dart';
import '../../../../components/ui/empty_state_widget.dart';
import '../../../../components/ui/app_loader.dart';
import '../../domain/app_notification.dart';
import '../providers/notification_provider.dart';

/// Écran des notifications utilisateur
class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(notificationProvider.notifier).loadNotifications(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final NotificationState state = ref.watch(notificationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.notificationsTitle),
        actions: [
          if (state.unreadCount > 0)
            TextButton.icon(
              onPressed: () =>
                  ref.read(notificationProvider.notifier).markAllAsRead(),
              icon: const Icon(Icons.done_all_rounded, size: 18),
              label: const Text(AppStrings.notificationsMarkAllRead),
            ),
        ],
      ),
      body: _buildBody(context, state),
    );
  }

  Widget _buildBody(BuildContext context, NotificationState state) {
    if (state.isLoading && state.notifications.isEmpty) {
      return const AppLoader(message: AppStrings.loading);
    }

    if (state.notifications.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.notifications_none_rounded,
        title: AppStrings.notificationsEmpty,
        subtitle: AppStrings.notificationsEmptySubtitle,
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(notificationProvider.notifier).loadNotifications(),
      color: AppColors.primary,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.space20,
          AppConstants.space8,
          AppConstants.space20,
          AppConstants.space32,
        ),
        itemCount: state.notifications.length,
        separatorBuilder: (_, __) =>
            const SizedBox(height: AppConstants.space8),
        itemBuilder: (final context, final index) =>
            _NotificationTile(
          notification: state.notifications[index],
          onTap: () => ref
              .read(notificationProvider.notifier)
              .markAsRead(state.notifications[index].id),
        ),
      ),
    );
  }
}

/// Tuile de notification premium
class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: notification.isRead
              ? AppColors.card
              : AppColors.primary.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          boxShadow: notification.isRead
              ? null
              : AppColors.shadowElevation1,
          border: notification.isRead
              ? null
              : Border.all(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  width: 1,
                ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppConstants.radiusL),
            onTap: onTap,
            splashFactory: InkSparkle.splashFactory,
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIcon(),
                  const SizedBox(width: AppConstants.space12),
                  Expanded(child: _buildContent(context)),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _buildIcon() {
    final (IconData icon, Color color) = switch (notification.type) {
      NotificationType.turnApproaching => (
          Icons.hourglass_top_rounded,
          AppColors.warning,
        ),
      NotificationType.turnReached => (
          Icons.celebration_rounded,
          AppColors.success,
        ),
      NotificationType.ticketCancelled => (
          Icons.cancel_rounded,
          AppColors.error,
        ),
      NotificationType.general => (
          Icons.info_outline_rounded,
          AppColors.info,
        ),
    };

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }

  Widget _buildContent(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  notification.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: notification.isRead
                            ? FontWeight.w500
                            : FontWeight.w700,
                      ),
                ),
              ),
              if (!notification.isRead) ...[
                const SizedBox(width: AppConstants.space8),
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppConstants.space4),
          Text(
            notification.message,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppConstants.space6),
          Text(
            TimeFormatter.timeAgo(notification.createdAt),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      );
}
