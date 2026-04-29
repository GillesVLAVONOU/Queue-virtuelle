import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/time_formatter.dart';
import '../../../../components/ui/empty_state_widget.dart';
import '../../../../components/ui/app_loader.dart';
import '../../../../components/ui/queue_status_badge.dart';
import '../../domain/history_item.dart';
import '../../../queue/domain/queue_ticket.dart';
import '../providers/history_provider.dart';

/// Écran affichant l'historique des tickets passés
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(historyProvider.notifier).loadHistory(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final HistoryState state = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.historyTitle),
      ),
      body: _buildBody(context, state),
    );
  }

  Widget _buildBody(BuildContext context, HistoryState state) {
    if (state.isLoading && state.items.isEmpty) {
      return const AppLoader(message: AppStrings.loading);
    }

    if (state.items.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.history_rounded,
        title: AppStrings.historyEmpty,
        subtitle: AppStrings.historyEmptySubtitle,
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(historyProvider.notifier).loadHistory(),
      color: AppColors.primary,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.space20,
          AppConstants.space8,
          AppConstants.space20,
          AppConstants.space32,
        ),
        itemCount: state.items.length,
        separatorBuilder: (_, __) =>
            const SizedBox(height: AppConstants.space12),
        itemBuilder: (final context, final index) =>
            _HistoryCard(item: state.items[index]),
      ),
    );
  }
}

/// Carte d'historique avec design premium
class _HistoryCard extends StatelessWidget {
  final HistoryItem item;

  const _HistoryCard({required this.item});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          boxShadow: AppColors.shadowElevation1,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: AppConstants.space12),
              _buildFooter(context),
            ],
          ),
        ),
      );

  Widget _buildHeader(BuildContext context) => Row(
        children: [
          Container(
            width: 48,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _accentColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: Text(
              item.ticket.ticketNumber,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _accentColor,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(width: AppConstants.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.ticket.serviceName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppConstants.space2),
                Text(
                  TimeFormatter.formatDateTime(item.ticket.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          QueueStatusBadge(status: item.ticket.status),
        ],
      );

  Widget _buildFooter(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.space12,
          vertical: AppConstants.space8,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.timer_outlined,
              size: 16,
              color: AppColors.textTertiary,
            ),
            const SizedBox(width: AppConstants.space6),
            Text(
              '${AppStrings.waitDurationPrefix} : ${item.waitDurationText}',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
      );

  Color get _accentColor =>
      item.ticket.status == TicketStatus.done
          ? AppColors.primary
          : AppColors.textTertiary;
}
