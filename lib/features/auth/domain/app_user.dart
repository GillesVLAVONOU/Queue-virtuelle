/// Rôle fonctionnel d'un utilisateur de la plateforme.
enum AppUserRole {
  client,
  staff;

  String get firestoreValue => switch (this) {
        AppUserRole.client => 'client',
        AppUserRole.staff => 'staff',
      };

  static AppUserRole fromFirestore(String? value) => switch (value) {
        'staff' => AppUserRole.staff,
        _ => AppUserRole.client,
      };
}

/// Entité utilisateur synchronisée avec Firebase Auth et Firestore.
class AppUser {
  final String id;
  final String firebaseUid;
  final String? currentTicketId;
  final AppUserRole role;
  final String? fcmToken;

  const AppUser({
    required this.id,
    required this.firebaseUid,
    required this.currentTicketId,
    required this.role,
    required this.fcmToken,
  });

  AppUser copyWith({
    String? id,
    String? firebaseUid,
    String? currentTicketId,
    AppUserRole? role,
    String? fcmToken,
    bool clearCurrentTicket = false,
    bool clearFcmToken = false,
  }) =>
      AppUser(
        id: id ?? this.id,
        firebaseUid: firebaseUid ?? this.firebaseUid,
        currentTicketId:
            clearCurrentTicket ? null : (currentTicketId ?? this.currentTicketId),
        role: role ?? this.role,
        fcmToken: clearFcmToken ? null : (fcmToken ?? this.fcmToken),
      );
}
