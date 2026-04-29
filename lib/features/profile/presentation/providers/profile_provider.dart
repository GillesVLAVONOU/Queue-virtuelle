import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/user_profile.dart';
import '../../data/mock_profile_repository.dart';

/// État du profil utilisateur
class ProfileState {
  final UserProfile? profile;
  final bool isLoading;
  final String? errorMessage;

  const ProfileState({
    this.profile,
    this.isLoading = false,
    this.errorMessage,
  });

  ProfileState copyWith({
    UserProfile? profile,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool clearProfile = false,
  }) =>
      ProfileState(
        profile: clearProfile ? null : (profile ?? this.profile),
        isLoading: isLoading ?? this.isLoading,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  /// Vérifie si un profil existe
  bool get hasProfile => profile != null;
}

/// Gestionnaire d'état du profil
class ProfileNotifier extends StateNotifier<ProfileState> {
  final MockProfileRepository _repository;

  ProfileNotifier(this._repository) : super(const ProfileState());

  /// Charge le profil utilisateur (null si aucun compte)
  Future<void> loadProfile() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final UserProfile? profile = await _repository.getProfile();
      state = ProfileState(profile: profile, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Erreur lors du chargement du profil',
      );
    }
  }

  /// Crée un nouveau profil utilisateur
  Future<void> createProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final UserProfile profile = await _repository.createProfile(
        UserProfile(
          id: 'user_${DateTime.now().millisecondsSinceEpoch}',
          firstName: firstName,
          lastName: lastName,
          email: email,
          phone: phone,
          totalTickets: 0,
          memberSince: DateTime.now(),
        ),
      );
      state = state.copyWith(profile: profile, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Erreur lors de la création du profil',
      );
    }
  }

  /// Met à jour le profil
  Future<void> updateProfile(UserProfile updatedProfile) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final UserProfile profile =
          await _repository.updateProfile(updatedProfile);
      state = state.copyWith(profile: profile, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Erreur lors de la mise à jour du profil',
      );
    }
  }

  /// Incrémente le compteur de tickets du profil
  void incrementTicketCount() {
    if (state.profile == null) return;
    final UserProfile updated = state.profile!.copyWith(
      totalTickets: state.profile!.totalTickets + 1,
    );
    _repository.updateProfile(updated);
    state = state.copyWith(profile: updated);
  }
}

/// Provider du profil
final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>(
  (final ref) => ProfileNotifier(MockProfileRepository()),
);
