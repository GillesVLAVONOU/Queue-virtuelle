import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/time_formatter.dart';
import '../../../../components/ui/app_button.dart';
import '../../../../components/ui/app_loader.dart';
import '../../../../components/ui/app_input.dart';
import '../../../../components/ui/empty_state_widget.dart';
import '../../domain/user_profile.dart';
import '../providers/profile_provider.dart';

/// Écran de profil utilisateur premium
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(profileProvider.notifier).loadProfile(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProfileState state = ref.watch(profileProvider);

    return Scaffold(
      body: state.isLoading && state.profile == null
          ? const AppLoader()
          : state.hasProfile
              ? _buildProfileContent(context, state.profile!)
              : _buildNoProfile(context),
    );
  }

  Widget _buildNoProfile(BuildContext context) => EmptyStateWidget(
        icon: Icons.person_outline_rounded,
        title: AppStrings.profileNoAccount,
        subtitle: AppStrings.profileNoAccountSubtitle,
        actionLabel: AppStrings.profileCreate,
        onAction: () => _showCreateProfileSheet(context),
      );

  void _showCreateProfileSheet(BuildContext context) {
    final TextEditingController firstNameController = TextEditingController();
    final TextEditingController lastNameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusXL),
        ),
      ),
      builder: (final sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppConstants.space20,
          AppConstants.space24,
          AppConstants.space20,
          MediaQuery.of(sheetContext).viewInsets.bottom + AppConstants.space24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.space20),
              Text(
                AppStrings.profileCreateTitle,
                style: Theme.of(sheetContext).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppConstants.space24),
              AppInput(
                label: AppStrings.profileFirstName,
                hint: AppStrings.profileFirstName,
                controller: firstNameController,
                prefixIcon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: AppConstants.space16),
              AppInput(
                label: AppStrings.profileLastName,
                hint: AppStrings.profileLastName,
                controller: lastNameController,
                prefixIcon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: AppConstants.space16),
              AppInput(
                label: AppStrings.profileEmail,
                hint: 'exemple@email.com',
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
              ),
              const SizedBox(height: AppConstants.space16),
              AppInput(
                label: AppStrings.profilePhone,
                hint: '+221 7X XXX XX XX',
                controller: phoneController,
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
              ),
              const SizedBox(height: AppConstants.space24),
              AppButton(
                label: AppStrings.profileCreate,
                icon: Icons.check_rounded,
                onPressed: () {
                  if (firstNameController.text.trim().isEmpty ||
                      lastNameController.text.trim().isEmpty) {
                    return;
                  }
                  ref.read(profileProvider.notifier).createProfile(
                        firstName: firstNameController.text.trim(),
                        lastName: lastNameController.text.trim(),
                        email: emailController.text.trim(),
                        phone: phoneController.text.trim(),
                      );
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle_rounded,
                              color: AppColors.onPrimary, size: 20),
                          SizedBox(width: AppConstants.space8),
                          Text(AppStrings.profileCreated),
                        ],
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
              ),
              const SizedBox(height: AppConstants.space8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, UserProfile profile) =>
      CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: _buildAvatarSection(context, profile),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.space20,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: AppConstants.space24),
                _buildStatsRow(context, profile),
                const SizedBox(height: AppConstants.space24),
                _buildInfoSection(context, profile),
                const SizedBox(height: AppConstants.space16),
                _buildMenuSection(context),
                const SizedBox(height: AppConstants.space40),
              ]),
            ),
          ),
        ],
      );

  Widget _buildAvatarSection(BuildContext context, UserProfile profile) =>
      Padding(
        padding: const EdgeInsets.only(top: AppConstants.space32),
        child: Column(
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  profile.initials,
                  style:
                      Theme.of(context).textTheme.displayMedium?.copyWith(
                            color: AppColors.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.space16),
            Text(
              profile.fullName,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppConstants.space4),
            Text(
              profile.email,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );

  Widget _buildStatsRow(BuildContext context, UserProfile profile) => Row(
        children: [
          Expanded(
            child: _buildStatCard(
              context,
              icon: Icons.confirmation_number_rounded,
              value: '${profile.totalTickets}',
              label: AppStrings.profileTotalTickets,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppConstants.space12),
          Expanded(
            child: _buildStatCard(
              context,
              icon: Icons.calendar_today_rounded,
              value: TimeFormatter.formatDate(profile.memberSince),
              label: AppStrings.profileMemberSince,
              color: AppColors.secondary,
            ),
          ),
        ],
      );

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) =>
      Container(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: AppConstants.space12),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppConstants.space2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );

  Widget _buildInfoSection(BuildContext context, UserProfile profile) =>
      Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          boxShadow: AppColors.shadowElevation1,
        ),
        child: Column(
          children: [
            _buildInfoTile(
              context,
              icon: Icons.person_outline_rounded,
              label: AppStrings.profileFullName,
              value: profile.fullName,
              isFirst: true,
            ),
            const Divider(height: 1, indent: 56),
            _buildInfoTile(
              context,
              icon: Icons.email_outlined,
              label: AppStrings.profileEmail,
              value: profile.email,
            ),
            const Divider(height: 1, indent: 56),
            _buildInfoTile(
              context,
              icon: Icons.phone_outlined,
              label: AppStrings.profilePhone,
              value: profile.phone,
              isLast: true,
            ),
          ],
        ),
      );

  Widget _buildInfoTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    bool isFirst = false,
    bool isLast = false,
  }) =>
      Padding(
        padding: EdgeInsets.fromLTRB(
          AppConstants.paddingM,
          isFirst ? AppConstants.space16 : AppConstants.space12,
          AppConstants.paddingM,
          isLast ? AppConstants.space16 : AppConstants.space12,
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textTertiary, size: 22),
            const SizedBox(width: AppConstants.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: AppConstants.space2),
                  Text(value, style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _buildMenuSection(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          boxShadow: AppColors.shadowElevation1,
        ),
        child: Column(
          children: [
            _buildMenuTile(
              context,
              icon: Icons.edit_outlined,
              label: AppStrings.profileEditProfile,
              onTap: () {},
              isFirst: true,
            ),
            const Divider(height: 1, indent: 56),
            _buildMenuTile(
              context,
              icon: Icons.settings_outlined,
              label: AppStrings.profileSettings,
              onTap: () {},
            ),
            const Divider(height: 1, indent: 56),
            _buildMenuTile(
              context,
              icon: Icons.info_outline_rounded,
              label: AppStrings.profileAbout,
              onTap: () {},
            ),
            const Divider(height: 1, indent: 56),
            _buildMenuTile(
              context,
              icon: Icons.logout_rounded,
              label: AppStrings.profileLogout,
              onTap: () {},
              isDestructive: true,
              isLast: true,
            ),
          ],
        ),
      );

  Widget _buildMenuTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
    bool isFirst = false,
    bool isLast = false,
  }) =>
      Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.vertical(
          top: isFirst
              ? const Radius.circular(AppConstants.radiusL)
              : Radius.zero,
          bottom: isLast
              ? const Radius.circular(AppConstants.radiusL)
              : Radius.zero,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.vertical(
            top: isFirst
                ? const Radius.circular(AppConstants.radiusL)
                : Radius.zero,
            bottom: isLast
                ? const Radius.circular(AppConstants.radiusL)
                : Radius.zero,
          ),
          splashFactory: InkSparkle.splashFactory,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingM,
              vertical: AppConstants.space16,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isDestructive
                      ? AppColors.error
                      : AppColors.textSecondary,
                  size: 22,
                ),
                const SizedBox(width: AppConstants.space16),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: isDestructive ? AppColors.error : null,
                        ),
                  ),
                ),
                if (!isDestructive)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textTertiary,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      );
}
