/// Type de notification
enum NotificationType {
  turnApproaching,
  turnReached,
  ticketCancelled,
  general,
}

/// Modèle de notification applicative
class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final String? ticketId;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.ticketId,
  });

  /// Crée une copie avec les champs modifiés
  AppNotification copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    bool? isRead,
    DateTime? createdAt,
    String? ticketId,
  }) =>
      AppNotification(
        id: id ?? this.id,
        title: title ?? this.title,
        message: message ?? this.message,
        type: type ?? this.type,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt ?? this.createdAt,
        ticketId: ticketId ?? this.ticketId,
      );
}
