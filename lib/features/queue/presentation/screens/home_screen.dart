import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../components/ui/app_loader.dart';
import '../../../../components/ui/queue_ticket_card.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/queue_service.dart';
import '../providers/queue_provider.dart';

/// Écran d'accueil principal de l'application.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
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
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.space20,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: AppConstants.space8),
                  _buildActiveTicketSection(context, state),
                  const SizedBox(height: AppConstants.space24),
                  _buildQuickActions(context),
                  const SizedBox(height: AppConstants.space32),
                  _buildServicesSection(context, state),
                  const SizedBox(height: AppConstants.space32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.space20,
          AppConstants.space24,
          AppConstants.space20,
          AppConstants.space20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.homeWelcome,
                        style:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                      ),
                      const SizedBox(height: AppConstants.space4),
                      Text(
                        AppStrings.homeTitle,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusM),
                  ),
                  child: const Icon(
                    Icons.domain_add_rounded,
                    color: AppColors.primary,
                    size: AppConstants.iconL,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.space6),
            Text(
              AppStrings.homeSubtitle,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );

  Widget _buildActiveTicketSection(BuildContext context, QueueState state) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(context, AppStrings.homeActiveTicket),
          const SizedBox(height: AppConstants.space12),
          if (state.hasActiveTicket)
            QueueTicketCard(
              ticket: state.activeTicket!,
              onTap: () => context.push('/tracking'),
            )
          else
            _buildNoActiveTicket(context),
        ],
      );

  Widget _buildNoActiveTicket(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingL,
          vertical: AppConstants.space28,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius:
                    BorderRadius.circular(AppConstants.radiusM),
              ),
              child: const Icon(
                Icons.confirmation_number_outlined,
                size: AppConstants.iconXL,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: AppConstants.space12),
            Text(
              AppStrings.homeNoActiveTicket,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: AppConstants.space4),
            Text(
              AppStrings.homeNoActiveTicketSubtitle,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );

  Widget _buildQuickActions(BuildContext context) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          boxShadow: AppColors.primaryButtonShadow,
        ),
        child: SizedBox(
          width: double.infinity,
          height: AppConstants.buttonHeightLarge,
          child: ElevatedButton.icon(
            onPressed: () => context.push('/take-ticket'),
            icon: const Icon(Icons.add_rounded, size: 22),
            label: Text(
              AppStrings.homeTakeTicket,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.onPrimary,
                  ),
            ),
          ),
        ),
      );

  Widget _buildServicesSection(BuildContext context, QueueState state) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(context, AppStrings.homeServices),
          const SizedBox(height: AppConstants.space12),
          if (state.isLoading && state.services.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppConstants.space32),
              child: AppLoader(),
            )
          else if (state.errorMessage != null && state.services.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppConstants.space24,
                ),
                child: Text(
                  state.errorMessage!,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else if (state.services.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: AppConstants.space24,
                ),
                child: Text(
                  AppStrings.takeTicketNoQueue,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ...state.services.map(
              (final service) => Padding(
                padding: const EdgeInsets.only(
                  bottom: AppConstants.space8,
                ),
                child: _ServicePreviewTile(
                  service: service,
                  onTap: () => context.push('/take-ticket'),
                ),
              ),
            ),
        ],
      );

  Widget _buildSectionTitle(BuildContext context, String title) => Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall,
      );
}

class _ServicePreviewTile extends StatelessWidget {
  final QueueService service;
  final VoidCallback onTap;

  const _ServicePreviewTile({
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          boxShadow: AppColors.shadowElevation1,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
            onTap: onTap,
            splashFactory: InkSparkle.splashFactory,
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.space12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: service.color.withValues(alpha: 0.1),
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusS),
                    ),
                    child: Icon(
                      service.icon,
                      color: service.color,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppConstants.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.name,
                          style:
                              Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppConstants.space2),
                        Text(
                          '${service.companyName} · ${service.location}',
                          style:
                              Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppConstants.space2),
                        Text(
                          '${service.currentQueueLength} en attente · ${service.queueLoadLabel}',
                          style:
                              Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textTertiary,
                    size: AppConstants.iconM,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
