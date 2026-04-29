import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/queue/presentation/screens/home_screen.dart';
import '../features/queue/presentation/screens/take_ticket_screen.dart';
import '../features/queue/presentation/screens/queue_tracking_screen.dart';
import '../features/history/presentation/screens/history_screen.dart';
import '../features/notifications/presentation/screens/notification_screen.dart';
import '../features/notifications/presentation/providers/notification_provider.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_strings.dart';

/// Clé de navigation globale pour le shell
final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'shell');

/// Configuration du routeur principal avec GoRouter
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (final context, final state, final child) =>
          _ScaffoldWithNavBar(child: child),
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (final context, final state) =>
              const NoTransitionPage(child: HomeScreen()),
        ),
        GoRoute(
          path: '/history',
          pageBuilder: (final context, final state) =>
              const NoTransitionPage(child: HistoryScreen()),
        ),
        GoRoute(
          path: '/notifications',
          pageBuilder: (final context, final state) =>
              const NoTransitionPage(child: NotificationScreen()),
        ),
        GoRoute(
          path: '/profile',
          pageBuilder: (final context, final state) =>
              const NoTransitionPage(child: ProfileScreen()),
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/take-ticket',
      builder: (final context, final state) => const TakeTicketScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/tracking',
      builder: (final context, final state) => const QueueTrackingScreen(),
    ),
  ],
);

/// Scaffold premium avec barre de navigation inférieure
class _ScaffoldWithNavBar extends ConsumerWidget {
  final Widget child;

  const _ScaffoldWithNavBar({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String location = GoRouterState.of(context).uri.path;
    final int unreadCount = ref.watch(
      notificationProvider.select((final s) => s.unreadCount),
    );

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowS,
              blurRadius: 12,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex(location),
          onDestinationSelected: (final index) =>
              _onDestinationSelected(context, index),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: AppStrings.navHome,
            ),
            const NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history_rounded),
              label: AppStrings.navHistory,
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: unreadCount > 0,
                label: Text(
                  '$unreadCount',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                backgroundColor: AppColors.error,
                child: const Icon(Icons.notifications_none_rounded),
              ),
              selectedIcon: Badge(
                isLabelVisible: unreadCount > 0,
                label: Text(
                  '$unreadCount',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                backgroundColor: AppColors.error,
                child: const Icon(Icons.notifications_rounded),
              ),
              label: AppStrings.navNotifications,
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: AppStrings.navProfile,
            ),
          ],
        ),
      ),
    );
  }

  int _selectedIndex(String location) {
    if (location.startsWith('/history')) return 1;
    if (location.startsWith('/notifications')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  void _onDestinationSelected(BuildContext context, int index) {
    final String path = switch (index) {
      1 => '/history',
      2 => '/notifications',
      3 => '/profile',
      _ => '/',
    };
    GoRouter.of(context).go(path);
  }
}
