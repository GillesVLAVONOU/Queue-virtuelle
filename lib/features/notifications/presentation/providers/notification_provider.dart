import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/app_notification.dart';
import '../../data/mock_notification_repository.dart';

/// État des notifications
class NotificationState {
  final List<AppNotification> notifications;
  final bool isLoading;
  final String? errorMessage;

  const NotificationState({
    this.notifications = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  NotificationState copyWith({
    List<AppNotification>? notifications,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) =>
      NotificationState(
        notifications: notifications ?? this.notifications,
        isLoading: isLoading ?? this.isLoading,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  /// Nombre de notifications non lues
  int get unreadCount =>
      notifications.where((final n) => !n.isRead).length;
}

/// Gestionnaire d'état des notifications
class NotificationNotifier extends StateNotifier<NotificationState> {
  final MockNotificationRepository _repository;

  NotificationNotifier(this._repository) : super(const NotificationState());

  /// Charge les notifications
  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final List<AppNotification> notifications =
          await _repository.getNotifications();
      state = state.copyWith(notifications: notifications, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Erreur lors du chargement des notifications',
      );
    }
  }

  /// Marque une notification comme lue
  Future<void> markAsRead(String notificationId) async {
    try {
      final List<AppNotification> updated =
          await _repository.markAsRead(notificationId);
      state = state.copyWith(notifications: updated);
    } catch (e) {
      // Silencieux
    }
  }

  /// Marque toutes les notifications comme lues
  Future<void> markAllAsRead() async {
    try {
      final List<AppNotification> updated = await _repository.markAllAsRead();
      state = state.copyWith(notifications: updated);
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Erreur lors de la mise à jour',
      );
    }
  }

  /// Ajoute une notification et met à jour l'état
  void addNotification(AppNotification notification) {
    _repository.addNotification(notification);
    state = state.copyWith(
      notifications: [notification, ...state.notifications],
    );
  }
}

/// Provider des notifications
final notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationState>(
  (final ref) => NotificationNotifier(MockNotificationRepository()),
);
