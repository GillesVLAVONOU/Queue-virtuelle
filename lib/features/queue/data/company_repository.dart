import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/company.dart';

/// Repository de lecture des entreprises.
class CompanyRepository {
  final FirebaseFirestore _firestore;

  const CompanyRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  Future<List<Company>> getCompanies() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection('companies')
        .where('isActive', isEqualTo: true)
        .get();

    final List<Company> companies = snapshot.docs
        .map((final document) => _mapCompany(document))
        .toList()
      ..sort((final left, final right) => left.name.compareTo(right.name));

    return companies;
  }

  Stream<List<Company>> watchCompanies() => _firestore
      .collection('companies')
      .where('isActive', isEqualTo: true)
      .snapshots()
      .map((final snapshot) {
    final List<Company> companies = snapshot.docs
        .map((final document) => _mapCompany(document))
        .toList()
      ..sort((final left, final right) => left.name.compareTo(right.name));
    return companies;
  });

  Company _mapCompany(QueryDocumentSnapshot<Map<String, dynamic>> document) {
    final Map<String, dynamic> data = document.data();
    return Company(
      id: data['id'] as String? ?? document.id,
      name: data['name'] as String? ?? 'Entreprise',
      type: CompanyType.fromFirestore(data['type'] as String?),
      location: data['location'] as String? ?? 'Non renseigné',
      isActive: data['isActive'] as bool? ?? false,
    );
  }
}
