import '../../queue/domain/queue_ticket.dart';
import '../../../core/utils/time_formatter.dart';

/// Élément d'historique — ticket terminé ou annulé
class HistoryItem {
  final QueueTicket ticket;
  final Duration actualWaitDuration;

  const HistoryItem({
    required this.ticket,
    required this.actualWaitDuration,
  });

  /// Temps réel d'attente formaté (délègue à TimeFormatter)
  String get waitDurationText =>
      TimeFormatter.formatMinutes(actualWaitDuration.inMinutes);
}
