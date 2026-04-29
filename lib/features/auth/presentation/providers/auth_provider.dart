import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../data/auth_service.dart';
import '../../domain/app_user.dart';

/// Initialisation asynchrone de Firebase.
final firebaseInitializationProvider = FutureProvider<FirebaseApp>(
  (final ref) => FirebaseService.initialize(),
);

/// Instance Firestore partagée.
final firestoreProvider = Provider<FirebaseFirestore>(
  (final ref) => FirebaseFirestore.instance,
);

/// Instance Firebase Auth partagée.
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (final ref) => FirebaseAuth.instance,
);

/// Instance FCM partagée.
final firebaseMessagingProvider = Provider<FirebaseMessaging>(
  (final ref) => FirebaseMessaging.instance,
);

/// Service d'authentification applicatif.
final authServiceProvider = Provider<AuthService>(
  (final ref) => AuthService(
    firebaseAuth: ref.read(firebaseAuthProvider),
    firestore: ref.read(firestoreProvider),
  ),
);

/// Service de notifications applicatives.
final notificationServiceProvider = Provider<NotificationService>(
  (final ref) => NotificationService(
    firebaseMessaging: ref.read(firebaseMessagingProvider),
    authService: ref.read(authServiceProvider),
  ),
);

/// État d'authentification Firebase.
final authStateProvider = StreamProvider<User?>(
  (final ref) => ref.read(authServiceProvider).authStateChanges(),
);

/// Utilisateur Firestore courant.
final currentAppUserProvider = StreamProvider<AppUser?>((final ref) {
  final User? firebaseUser = ref.watch(authStateProvider).value;
  if (firebaseUser == null) {
    return Stream<AppUser?>.value(null);
  }

  return ref.read(authServiceProvider).watchAppUser(firebaseUser.uid);
});

/// Bootstrap de session anonyme et synchronisation FCM.
final appBootstrapProvider = FutureProvider<void>((final ref) async {
  await ref.read(firebaseInitializationProvider.future);

  final AuthService authService = ref.read(authServiceProvider);
  final User firebaseUser =
      authService.getCurrentUser() ??
          await authService.signInAnonymously().timeout(
                const Duration(seconds: 12),
                onTimeout: () => throw FirebaseAuthException(
                  code: 'auth-timeout',
                  message:
                      'L\'authentification anonyme prend trop de temps. Vérifie que Anonymous est activé dans Firebase Authentication.',
                ),
              );

  await authService.ensureUserDocument().timeout(
        const Duration(seconds: 12),
        onTimeout: () => throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'firestore-timeout',
          message:
              'La création du document utilisateur prend trop de temps. Vérifie que Firestore Database est créé.',
        ),
      );

  // Les notifications ne doivent jamais bloquer l'ouverture de l'application.
  Future<void>.microtask(
    () => ref.read(notificationServiceProvider).initialize(firebaseUser.uid),
  );
});
