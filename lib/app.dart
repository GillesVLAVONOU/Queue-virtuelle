import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'components/ui/app_loader.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'routes/app_router.dart';

/// Widget racine de l'application Queue Virtuelle.
class QueueVirtuelleApp extends ConsumerWidget {
  const QueueVirtuelleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<FirebaseApp> firebaseInitialization =
        ref.watch(firebaseInitializationProvider);

    if (firebaseInitialization.isLoading) {
      return MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: AppLoader(
              message: 'Connexion à Firebase...',
            ),
          ),
        ),
      );
    }

    if (firebaseInitialization.hasError) {
      return MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingL),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      color: Colors.redAccent,
                      size: 56,
                    ),
                    const SizedBox(height: AppConstants.space16),
                    Text(
                      'Firebase n\'a pas pu démarrer.',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppConstants.space12),
                    Text(
                      '${firebaseInitialization.error}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.black87,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppConstants.space16),
                    Text(
                      'Ajoute les valeurs Firebase via --dart-define pour initialiser l\'application.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.black54,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final AsyncValue<void> bootstrap = ref.watch(appBootstrapProvider);

    if (bootstrap.isLoading) {
      return MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(
            child: AppLoader(
              message: 'Initialisation sécurisée...',
            ),
          ),
        ),
      );
    }

    if (bootstrap.hasError) {
      return MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingL),
              child: Text(
                'Erreur d\'initialisation Firebase.\n${bootstrap.error}',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
