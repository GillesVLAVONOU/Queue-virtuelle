import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../../features/notifications/domain/app_notification.dart';
import '../../features/queue/domain/queue_ticket.dart';
import '../../features/auth/data/auth_service.dart';

/// Service centralisant Firebase Cloud Messaging et les alertes métier.
class NotificationService {
  final FirebaseMessaging _firebaseMessaging;
  final AuthService _authService;

  const NotificationService({
    required FirebaseMessaging firebaseMessaging,
    required AuthService authService,
  })  : _firebaseMessaging = firebaseMessaging,
        _authService = authService;

  Future<void> initialize(String firebaseUid) async {
    try {
      await _firebaseMessaging.requestPermission();
      final String? token = await _firebaseMessaging.getToken();

      await _authService.updateFcmToken(
        firebaseUid: firebaseUid,
        fcmToken: token,
      );
    } catch (error, stackTrace) {
      debugPrint(
        '[NotificationService] Initialisation FCM ignorée: $error',
      );
      debugPrint(stackTrace.toString());
    }
  }

  Stream<RemoteMessage> foregroundMessages() => FirebaseMessaging.onMessage;

  AppNotification? buildTicketAlert({
    required QueueTicket? previousTicket,
    required QueueTicket currentTicket,
  }) {
    final bool reachedThreshold =
        currentTicket.status == TicketStatus.waiting &&
            currentTicket.peopleAhead <= 2 &&
            (previousTicket == null || previousTicket.peopleAhead > 2);

    final bool isCalled =
        currentTicket.status == TicketStatus.called &&
            previousTicket?.status != TicketStatus.called;

    if (!reachedThreshold && !isCalled) {
      return null;
    }

    return AppNotification(
      id: '${currentTicket.id}_${DateTime.now().millisecondsSinceEpoch}',
      title: isCalled ? 'Votre tour approche' : 'Préparez-vous',
      message: 'Votre tour approche. Merci de vous présenter.',
      type: isCalled
          ? NotificationType.turnReached
          : NotificationType.turnApproaching,
      isRead: false,
      createdAt: DateTime.now(),
      ticketId: currentTicket.id,
    );
  }
}
