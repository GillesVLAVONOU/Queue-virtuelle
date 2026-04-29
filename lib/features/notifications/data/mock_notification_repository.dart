import '../domain/app_notification.dart';

/// Repository in-memory pour les notifications
class MockNotificationRepository {
  final List<AppNotification> _notifications = [];

  /// Récupère toutes les notifications
  Future<List<AppNotification>> getNotifications() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_notifications);
  }

  /// Ajoute une notification (en tête de liste)
  void addNotification(AppNotification notification) =>
      _notifications.insert(0, notification);

  /// Marque une notification comme lue
  Future<List<AppNotification>> markAsRead(String notificationId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final int index =
        _notifications.indexWhere((final n) => n.id == notificationId);
    if (index >= 0) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
    return List.unmodifiable(_notifications);
  }

  /// Marque toutes les notifications comme lues
  Future<List<AppNotification>> markAllAsRead() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    return List.unmodifiable(_notifications);
  }
}
