/// Typologie d'entreprise supportée par la plateforme.
enum CompanyType {
  bank,
  hospital,
  restaurant,
  admin;

  String get firestoreValue => name;

  String get label => switch (this) {
        CompanyType.bank => 'Banque',
        CompanyType.hospital => 'Hôpital',
        CompanyType.restaurant => 'Restaurant',
        CompanyType.admin => 'Administration',
      };

  static CompanyType fromFirestore(String? value) => switch (value) {
        'hospital' => CompanyType.hospital,
        'restaurant' => CompanyType.restaurant,
        'admin' => CompanyType.admin,
        _ => CompanyType.bank,
      };
}

/// Entité représentant une entreprise exploitant des files.
class Company {
  final String id;
  final String name;
  final CompanyType type;
  final String location;
  final bool isActive;

  const Company({
    required this.id,
    required this.name,
    required this.type,
    required this.location,
    required this.isActive,
  });
}
