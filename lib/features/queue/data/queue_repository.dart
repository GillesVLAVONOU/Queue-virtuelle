import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../domain/business_queue.dart';
import '../domain/company.dart';
import '../domain/queue_service.dart';

/// Repository de lecture des files d'attente.
class QueueRepository {
  final FirebaseFirestore _firestore;

  const QueueRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  Future<List<BusinessQueue>> getQueuesByCompany(String companyId) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection('queues')
        .where('companyId', isEqualTo: companyId)
        .where('isOpen', isEqualTo: true)
        .get();

    final List<BusinessQueue> queues = snapshot.docs
        .map((final document) => _mapQueue(document))
        .toList()
      ..sort((final left, final right) => left.name.compareTo(right.name));

    return queues;
  }

  Stream<List<BusinessQueue>> watchQueuesByCompany(String companyId) => _firestore
      .collection('queues')
      .where('companyId', isEqualTo: companyId)
      .where('isOpen', isEqualTo: true)
      .snapshots()
      .map((final snapshot) {
    final List<BusinessQueue> queues = snapshot.docs
        .map((final document) => _mapQueue(document))
        .toList()
      ..sort((final left, final right) => left.name.compareTo(right.name));
    return queues;
  });

  Stream<List<QueueService>> watchQueueServices() => _firestore
      .collection('companies')
      .where('isActive', isEqualTo: true)
      .snapshots()
      .asyncMap((final companySnapshot) async {
    final List<Company> companies = companySnapshot.docs
        .map(
          (final document) => Company(
            id: document.data()['id'] as String? ?? document.id,
            name: document.data()['name'] as String? ?? 'Entreprise',
            type: CompanyType.fromFirestore(document.data()['type'] as String?),
            location: document.data()['location'] as String? ?? 'Non renseigné',
            isActive: document.data()['isActive'] as bool? ?? false,
          ),
        )
        .toList();

    final List<QueueService> services = <QueueService>[];

    for (final Company company in companies) {
      final QuerySnapshot<Map<String, dynamic>> waitingSnapshot = await _firestore
          .collection('tickets')
          .where('companyId', isEqualTo: company.id)
          .where('status', isEqualTo: 'waiting')
          .get();

      final Map<String, int> waitingByQueue = <String, int>{};
      for (final QueryDocumentSnapshot<Map<String, dynamic>> ticket
          in waitingSnapshot.docs) {
        final String queueId = ticket.data()['queueId'] as String? ?? '';
        waitingByQueue.update(queueId, (final value) => value + 1, ifAbsent: () => 1);
      }

      final QuerySnapshot<Map<String, dynamic>> queueSnapshot = await _firestore
          .collection('queues')
          .where('companyId', isEqualTo: company.id)
          .where('isOpen', isEqualTo: true)
          .get();

      for (final QueryDocumentSnapshot<Map<String, dynamic>> queueDocument
          in queueSnapshot.docs) {
        final BusinessQueue queue = _mapQueue(queueDocument);
        services.add(
          QueueService(
            id: queue.id,
            companyId: company.id,
            companyName: company.name,
            companyType: company.type,
            location: company.location,
            name: queue.name,
            description: '${company.type.label} · ${company.location}',
            icon: _iconForCompanyType(company.type),
            color: _colorForCompanyType(company.type),
            currentQueueLength: waitingByQueue[queue.id] ?? 0,
            averageWaitMinutes: queue.averageServiceTime,
            isAvailable: queue.isOpen,
          ),
        );
      }
    }

    services.sort((final left, final right) {
      final int companyCompare = left.companyName.compareTo(right.companyName);
      if (companyCompare != 0) {
        return companyCompare;
      }
      return left.name.compareTo(right.name);
    });

    return services;
  });

  BusinessQueue _mapQueue(QueryDocumentSnapshot<Map<String, dynamic>> document) {
    final Map<String, dynamic> data = document.data();
    return BusinessQueue(
      id: data['id'] as String? ?? document.id,
      companyId: data['companyId'] as String? ?? '',
      name: data['name'] as String? ?? 'File',
      currentTicketNumber: data['currentTicketNumber'] as int? ?? 0,
      averageServiceTime: data['averageServiceTime'] as int? ?? 5,
      isOpen: data['isOpen'] as bool? ?? false,
    );
  }

  IconData _iconForCompanyType(CompanyType type) => switch (type) {
        CompanyType.bank => Icons.account_balance_rounded,
        CompanyType.hospital => Icons.local_hospital_rounded,
        CompanyType.restaurant => Icons.restaurant_rounded,
        CompanyType.admin => Icons.apartment_rounded,
      };

  Color _colorForCompanyType(CompanyType type) => switch (type) {
        CompanyType.bank => const Color(0xFF0F6CBD),
        CompanyType.hospital => const Color(0xFFD32F2F),
        CompanyType.restaurant => const Color(0xFFEF6C00),
        CompanyType.admin => const Color(0xFF2E7D32),
      };
}
