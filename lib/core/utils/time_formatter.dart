import 'package:intl/intl.dart';

/// Utilitaire de formatage de dates et durées
abstract final class TimeFormatter {
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _dateTimeFormat = DateFormat('dd/MM/yyyy à HH:mm');

  /// Formate une date en "dd/MM/yyyy"
  static String formatDate(DateTime date) => _dateFormat.format(date);

  /// Formate une heure en "HH:mm"
  static String formatTime(DateTime date) => _timeFormat.format(date);

  /// Formate une date complète en "dd/MM/yyyy à HH:mm"
  static String formatDateTime(DateTime date) => _dateTimeFormat.format(date);

  /// Formate les minutes en texte lisible ("12 min", "1h 05min")
  static String formatMinutes(int minutes) {
    if (minutes < 60) return '$minutes min';
    final int hours = minutes ~/ 60;
    final int remainingMinutes = minutes % 60;
    return remainingMinutes > 0
        ? '${hours}h ${remainingMinutes.toString().padLeft(2, '0')}min'
        : '${hours}h';
  }

  /// Retourne un texte relatif ("Il y a 5 min", "Il y a 2h", etc.)
  static String timeAgo(DateTime dateTime) {
    final Duration diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays}j';
    return formatDate(dateTime);
  }
}
