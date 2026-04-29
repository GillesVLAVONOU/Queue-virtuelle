import '../domain/user_profile.dart';

/// Repository in-memory pour le profil utilisateur
class MockProfileRepository {
  UserProfile? _profile;

  /// Récupère le profil (null si aucun compte créé)
  Future<UserProfile?> getProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _profile;
  }

  /// Crée un nouveau profil utilisateur
  Future<UserProfile> createProfile(UserProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _profile = profile;
    return _profile!;
  }

  /// Met à jour le profil utilisateur
  Future<UserProfile> updateProfile(UserProfile updatedProfile) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _profile = updatedProfile;
    return _profile!;
  }
}
