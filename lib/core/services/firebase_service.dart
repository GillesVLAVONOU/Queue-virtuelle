import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../firebase_options.dart';

/// Service centralisant l'initialisation Firebase.
abstract final class FirebaseService {
  static Future<FirebaseApp> initialize() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        final FirebaseApp existingApp = Firebase.apps.first;
        _log('Firebase déjà initialisé: ${existingApp.name}');
        return existingApp;
      }

      final FirebaseOptions options = DefaultFirebaseOptions.currentPlatform;
      _validateOptions(options);

      final FirebaseApp app = await Firebase.initializeApp(
        options: options,
      );

      _log('Firebase initialisé avec succès: ${app.name}');
      return app;
    } on FirebaseException catch (error, stackTrace) {
      _log(
        'Erreur Firebase [${error.code}] ${error.message}',
        stackTrace: stackTrace,
      );
      rethrow;
    } catch (error, stackTrace) {
      _log(
        'Erreur inattendue lors de l\'initialisation Firebase: $error',
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  static void _validateOptions(FirebaseOptions options) {
    final List<String> missingKeys = <String>[
      if (options.apiKey.isEmpty) 'apiKey',
      if (options.appId.isEmpty) 'appId',
      if (options.projectId.isEmpty) 'projectId',
      if (options.messagingSenderId.isEmpty) 'messagingSenderId',
    ];

    if (missingKeys.isEmpty) {
      return;
    }

    throw FirebaseException(
      plugin: 'firebase_core',
      code: 'missing-options',
      message: 'Configuration Firebase incomplète: ${missingKeys.join(', ')}',
    );
  }

  static void _log(
    String message, {
    StackTrace? stackTrace,
  }) {
    debugPrint('[FirebaseService] $message');
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
  }
}
