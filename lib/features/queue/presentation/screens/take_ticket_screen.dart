import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../components/ui/app_button.dart';
import '../../../../components/ui/app_loader.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/queue_service.dart';
import '../../domain/queue_ticket.dart';
import '../providers/queue_provider.dart';
import '../widgets/service_card.dart';

/// Écran de prise de ticket multi-entreprises.
class TakeTicketScreen extends ConsumerStatefulWidget {
  const TakeTicketScreen({super.key});

  @override
  ConsumerState<TakeTicketScreen> createState() => _TakeTicketScreenState();
}

class _TakeTicketScreenState extends ConsumerState<TakeTicketScreen> {
  QueueService? _selectedService;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(queueProvider.notifier).loadServices(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final QueueState state = ref.watch(queueProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.takeTicketTitle),
      ),
      body: state.isLoading && state.companies.isEmpty
          ? const AppLoader(message: AppStrings.loading)
          : _buildContent(context, state),
      bottomNavigationBar: _buildBottomBar(context, state),
    );
  }

  Widget _buildContent(BuildContext context, QueueState state) => ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.space20,
          AppConstants.space8,
          AppConstants.space20,
          AppConstants.space20,
        ),
        children: [
          Text(
            AppStrings.takeTicketSubtitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppConstants.space6),
          Text(
            AppStrings.takeTicketDescription,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (state.errorMessage != null) ...[
            const SizedBox(height: AppConstants.space16),
            Text(
              state.errorMessage!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.error,
                  ),
            ),
          ],
          const SizedBox(height: AppConstants.space24),
          Text(
            AppStrings.takeTicketChooseCompany,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.space12),
          if (state.companies.isEmpty)
            _buildEmptyBlock(AppStrings.takeTicketNoCompany)
          else
            Wrap(
              spacing: AppConstants.space8,
              runSpacing: AppConstants.space8,
              children: state.companies.map(
                (final company) => ChoiceChip(
                  label: Text(company.name),
                  selected: state.selectedCompanyId == company.id,
                  onSelected: (_) {
                    ref.read(queueProvider.notifier).selectCompany(company.id);
                    setState(() => _selectedService = null);
                  },
                ),
              ).toList(),
            ),
          const SizedBox(height: AppConstants.space24),
          Text(
            AppStrings.takeTicketChoosePriority,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.space12),
          Wrap(
            spacing: AppConstants.space8,
            runSpacing: AppConstants.space8,
            children: TicketPriorityLevel.values.map(
              (final priorityLevel) => ChoiceChip(
                label: Text(_priorityLabel(priorityLevel)),
                selected: state.selectedPriorityLevel == priorityLevel,
                onSelected: (_) => ref
                    .read(queueProvider.notifier)
                    .selectPriorityLevel(priorityLevel),
              ),
            ).toList(),
          ),
          const SizedBox(height: AppConstants.space24),
          Text(
            AppStrings.takeTicketChooseQueue,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.space12),
          if (state.companyQueues.isEmpty)
            _buildEmptyBlock(AppStrings.takeTicketNoQueue)
          else
            ...state.companyQueues.map(
              (final service) => Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.space12),
                child: ServiceCard(
                  service: service,
                  isSelected: _selectedService?.id == service.id,
                  onTap: () => setState(() => _selectedService = service),
                ),
              ),
            ),
        ],
      );

  Widget _buildBottomBar(BuildContext context, QueueState state) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: AppColors.shadowElevation2,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.space20,
              AppConstants.space12,
              AppConstants.space20,
              AppConstants.space12,
            ),
            child: AppButton(
              label: AppStrings.takeTicketConfirm,
              icon: Icons.confirmation_number_rounded,
              size: AppButtonSize.large,
              isLoading: state.isLoading,
              onPressed: _selectedService != null
                  ? () => _onConfirmTicket(state)
                  : null,
            ),
          ),
        ),
      );

  Widget _buildEmptyBlock(String message) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.paddingM),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: Text(
          message,
          textAlign: TextAlign.center,
        ),
      );

  Future<void> _onConfirmTicket(QueueState state) async {
    if (_selectedService == null) {
      return;
    }

    await ref.read(queueProvider.notifier).createTicket(_selectedService!);

    if (!mounted) {
      return;
    }

    final QueueState updatedState = ref.read(queueProvider);
    if (updatedState.hasActiveTicket) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.onPrimary,
                size: 20,
              ),
              const SizedBox(width: AppConstants.space8),
              Expanded(
                child: Text(
                  '${AppStrings.takeTicketSuccess} ${updatedState.activeTicket!.ticketNumber}',
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.success,
        ),
      );
      context.go('/tracking');
    }
  }

  String _priorityLabel(TicketPriorityLevel priorityLevel) =>
      switch (priorityLevel) {
        TicketPriorityLevel.normal => AppStrings.takeTicketPriorityStandard,
        TicketPriorityLevel.vip => AppStrings.takeTicketPriorityVip,
        TicketPriorityLevel.urgency => AppStrings.takeTicketPriorityUrgency,
      };
}
