import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/queue_ticket.dart';

/// Repository métier des tickets temps réel.
class TicketRepository {
  final FirebaseFirestore _firestore;

  const TicketRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  Future<QueueTicket> createTicket({
    required String queueId,
    required String companyId,
    required String userId,
    TicketPriorityLevel priorityLevel = TicketPriorityLevel.normal,
  }) async {
    final DocumentReference<Map<String, dynamic>> queueReference =
        _firestore.collection('queues').doc(queueId);
    final DocumentReference<Map<String, dynamic>> companyReference =
        _firestore.collection('companies').doc(companyId);
    final DocumentReference<Map<String, dynamic>> userReference =
        _firestore.collection('users').doc(userId);
    final DocumentReference<Map<String, dynamic>> ticketReference =
        _firestore.collection('tickets').doc();

    final DateTime createdAt = DateTime.now().toUtc();

    await _firestore.runTransaction((final transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> queueSnapshot =
          await transaction.get(queueReference);
      final DocumentSnapshot<Map<String, dynamic>> companySnapshot =
          await transaction.get(companyReference);
      final DocumentSnapshot<Map<String, dynamic>> userSnapshot =
          await transaction.get(userReference);

      if (!queueSnapshot.exists) {
        throw StateError('La file sélectionnée est introuvable.');
      }

      if (!companySnapshot.exists) {
        throw StateError('L\'entreprise sélectionnée est introuvable.');
      }

      final Map<String, dynamic> queueData =
          queueSnapshot.data() ?? <String, dynamic>{};
      final Map<String, dynamic> companyData =
          companySnapshot.data() ?? <String, dynamic>{};
      final Map<String, dynamic> userData =
          userSnapshot.data() ?? <String, dynamic>{};

      final String? currentTicketId = userData['currentTicketId'] as String?;
      if (currentTicketId != null && currentTicketId.isNotEmpty) {
        throw StateError(
          'Un ticket actif existe déjà pour cet utilisateur.',
        );
      }

      final int nextTicketNumber =
          (queueData['currentTicketNumber'] as int? ?? 0) + 1;
      final String companyType = companyData['type'] as String? ?? 'bank';

      transaction.update(
        queueReference,
        <String, dynamic>{
          'currentTicketNumber': nextTicketNumber,
        },
      );

      transaction.set(
        ticketReference,
        <String, dynamic>{
          'id': ticketReference.id,
          'queueId': queueId,
          'queueName': queueData['name'] as String? ?? 'File',
          'companyId': companyId,
          'companyName': companyData['name'] as String? ?? 'Entreprise',
          'userId': userId,
          'ticketNumber': _buildTicketNumber(companyType, nextTicketNumber),
          'status': TicketStatus.waiting.firestoreValue,
          'position': 0,
          'peopleAhead': 0,
          'estimatedMinutes': 0,
          'initialPeopleAhead': 0,
          'priorityLevel': priorityLevel.firestoreValue,
          'createdAt': Timestamp.fromDate(createdAt),
          'completedAt': null,
        },
      );

      transaction.set(
        userReference,
        <String, dynamic>{
          'id': userId,
          'firebaseUid': userId,
          'currentTicketId': ticketReference.id,
        },
        SetOptions(merge: true),
      );
    });

    await _recomputeQueueMetrics(queueId);

    final DocumentSnapshot<Map<String, dynamic>> createdTicket =
        await ticketReference.get();

    return _mapTicketFromData(
      ticketReference.id,
      createdTicket.data() ?? <String, dynamic>{},
    );
  }

  Stream<QueueTicket?> listenUserTicketRealtime(String userId) => _firestore
      .collection('users')
      .doc(userId)
      .snapshots()
      .asyncExpand((final userSnapshot) {
    final String? ticketId = userSnapshot.data()?['currentTicketId'] as String?;

    if (ticketId == null || ticketId.isEmpty) {
      return Stream<QueueTicket?>.value(null);
    }

    final DocumentReference<Map<String, dynamic>> ticketReference =
        _firestore.collection('tickets').doc(ticketId);

    return ticketReference.snapshots().asyncExpand((final ticketSnapshot) {
      if (!ticketSnapshot.exists) {
        return Stream<QueueTicket?>.value(null);
      }

      final Map<String, dynamic> ticketData =
          ticketSnapshot.data() ?? <String, dynamic>{};
      final String queueId = ticketData['queueId'] as String? ?? '';

      return _firestore
          .collection('tickets')
          .where('queueId', isEqualTo: queueId)
          .snapshots()
          .asyncMap(
        (final queueSnapshot) async {
          final DocumentSnapshot<Map<String, dynamic>> queueDocument =
              await _firestore.collection('queues').doc(queueId).get();
          final int averageServiceTime =
              queueDocument.data()?['averageServiceTime'] as int? ?? 0;

          final QueueTicket liveTicket = _buildLiveTicket(
            ticketId: ticketSnapshot.id,
            ticketData: ticketData,
            queueDocuments: queueSnapshot.docs,
            averageServiceTime: averageServiceTime,
          );

          await _syncComputedFields(liveTicket);

          return liveTicket;
        },
      );
    });
  });

  Future<void> updateTicketStatus(
    String ticketId,
    TicketStatus status,
  ) async {
    final DocumentReference<Map<String, dynamic>> ticketReference =
        _firestore.collection('tickets').doc(ticketId);
    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await ticketReference.get();

    if (!snapshot.exists) {
      throw StateError('Le ticket demandé est introuvable.');
    }

    final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
    final String queueId = data['queueId'] as String? ?? '';
    final String userId = data['userId'] as String? ?? '';

    await ticketReference.update(
      <String, dynamic>{
        'status': status.firestoreValue,
        'completedAt': status.isTerminal ? FieldValue.serverTimestamp() : null,
      },
    );

    if (status.isTerminal) {
      await _firestore.collection('users').doc(userId).set(
            <String, dynamic>{
              'currentTicketId': null,
            },
            SetOptions(merge: true),
          );
    }

    await _recomputeQueueMetrics(queueId);
  }

  QueueTicket _buildLiveTicket({
    required String ticketId,
    required Map<String, dynamic> ticketData,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> queueDocuments,
    required int averageServiceTime,
  }) {
    final QueueTicket baseTicket = _mapTicketFromData(ticketId, ticketData);

    if (baseTicket.status.isTerminal) {
      return baseTicket.copyWith(
        position: 0,
        peopleAhead: 0,
        estimatedMinutes: 0,
      );
    }

    final List<QueueTicket> activeTickets = queueDocuments
        .map(
          (final document) => _mapTicketFromData(document.id, document.data()),
        )
        .where((final ticket) => ticket.status.isActive)
        .toList()
      ..sort(_compareTickets);

    final int index = activeTickets.indexWhere(
      (final ticket) => ticket.id == baseTicket.id,
    );

    if (baseTicket.status == TicketStatus.called) {
      return baseTicket.copyWith(
        position: 0,
        peopleAhead: 0,
        estimatedMinutes: 0,
      );
    }

    final int peopleAhead = index < 0 ? 0 : index;
    final int position = peopleAhead + 1;
    return baseTicket.copyWith(
      position: position,
      peopleAhead: peopleAhead,
      estimatedMinutes: peopleAhead * averageServiceTime,
      initialPeopleAhead: baseTicket.initialPeopleAhead == 0
          ? peopleAhead
          : baseTicket.initialPeopleAhead,
    );
  }

  Future<void> _recomputeQueueMetrics(String queueId) async {
    final QuerySnapshot<Map<String, dynamic>> ticketSnapshot = await _firestore
        .collection('tickets')
        .where('queueId', isEqualTo: queueId)
        .get();

    final List<QueueTicket> activeTickets = ticketSnapshot.docs
        .map((final document) => _mapTicketFromData(document.id, document.data()))
        .where((final ticket) => ticket.status.isActive)
        .toList()
      ..sort(_compareTickets);

    final DocumentSnapshot<Map<String, dynamic>> queueSnapshot =
        await _firestore.collection('queues').doc(queueId).get();
    final int averageServiceTime =
        queueSnapshot.data()?['averageServiceTime'] as int? ?? 0;

    final WriteBatch batch = _firestore.batch();

    for (int index = 0; index < activeTickets.length; index++) {
      final QueueTicket ticket = activeTickets[index];
      final bool isCalled = ticket.status == TicketStatus.called;
      final int peopleAhead = isCalled ? 0 : index;
      final int position = isCalled ? 0 : peopleAhead + 1;

      batch.update(
        _firestore.collection('tickets').doc(ticket.id),
        <String, dynamic>{
          'position': position,
          'peopleAhead': peopleAhead,
          'estimatedMinutes': peopleAhead * averageServiceTime,
          'initialPeopleAhead': ticket.initialPeopleAhead == 0
              ? peopleAhead
              : ticket.initialPeopleAhead,
        },
      );
    }

    await batch.commit();
  }

  Future<void> _syncComputedFields(QueueTicket ticket) async {
    final DocumentReference<Map<String, dynamic>> reference =
        _firestore.collection('tickets').doc(ticket.id);

    await reference.set(
      <String, dynamic>{
        'position': ticket.position,
        'peopleAhead': ticket.peopleAhead,
        'estimatedMinutes': ticket.estimatedMinutes,
        'initialPeopleAhead': ticket.initialPeopleAhead,
      },
      SetOptions(merge: true),
    );
  }

  int _compareTickets(QueueTicket left, QueueTicket right) {
    final int priorityCompare =
        right.priorityLevel.weight.compareTo(left.priorityLevel.weight);

    if (priorityCompare != 0) {
      return priorityCompare;
    }

    return left.createdAt.compareTo(right.createdAt);
  }

  QueueTicket _mapTicketFromData(
    String ticketId,
    Map<String, dynamic> data,
  ) {
    final Timestamp? createdAtTimestamp = data['createdAt'] as Timestamp?;
    final Timestamp? completedAtTimestamp = data['completedAt'] as Timestamp?;

    return QueueTicket(
      id: data['id'] as String? ?? ticketId,
      queueId: data['queueId'] as String? ?? '',
      queueName: data['queueName'] as String? ?? 'File',
      companyId: data['companyId'] as String? ?? '',
      companyName: data['companyName'] as String? ?? 'Entreprise',
      userId: data['userId'] as String? ?? '',
      ticketNumber: data['ticketNumber'] as String? ?? '',
      status: TicketStatus.fromFirestore(data['status'] as String?),
      position: data['position'] as int? ?? 0,
      peopleAhead: data['peopleAhead'] as int? ?? 0,
      estimatedMinutes: data['estimatedMinutes'] as int? ?? 0,
      initialPeopleAhead: data['initialPeopleAhead'] as int? ?? 0,
      createdAt: createdAtTimestamp?.toDate() ?? DateTime.now(),
      completedAt: completedAtTimestamp?.toDate(),
      priorityLevel:
          TicketPriorityLevel.fromFirestore(data['priorityLevel'] as String?),
    );
  }

  String _buildTicketNumber(String companyType, int number) {
    final String prefix = switch (companyType) {
      'hospital' => 'H',
      'restaurant' => 'R',
      'admin' => 'A',
      _ => 'B',
    };

    return '$prefix-${number.toString().padLeft(3, '0')}';
  }
}
