/// Statut d'un ticket dans la file d'attente.
enum TicketStatus {
  waiting,
  called,
  done,
  cancelled;

  bool get isActive => this == waiting || this == called;

  bool get isTerminal => this == done || this == cancelled;

  String get firestoreValue => name;

  static TicketStatus fromFirestore(String? value) => switch (value) {
        'called' => TicketStatus.called,
        'done' => TicketStatus.done,
        'cancelled' => TicketStatus.cancelled,
        _ => TicketStatus.waiting,
      };
}

/// Niveau de priorité métier du ticket.
enum TicketPriorityLevel {
  normal,
  vip,
  urgency;

  String get firestoreValue => switch (this) {
        TicketPriorityLevel.normal => 'normal',
        TicketPriorityLevel.vip => 'vip',
        TicketPriorityLevel.urgency => 'urgence',
      };

  String get label => switch (this) {
        TicketPriorityLevel.normal => 'Standard',
        TicketPriorityLevel.vip => 'VIP',
        TicketPriorityLevel.urgency => 'Urgence',
      };

  int get weight => switch (this) {
        TicketPriorityLevel.urgency => 3,
        TicketPriorityLevel.vip => 2,
        TicketPriorityLevel.normal => 1,
      };

  static TicketPriorityLevel fromFirestore(String? value) => switch (value) {
        'vip' => TicketPriorityLevel.vip,
        'urgence' => TicketPriorityLevel.urgency,
        _ => TicketPriorityLevel.normal,
      };
}

/// Entité représentant un ticket temps réel.
class QueueTicket {
  final String id;
  final String queueId;
  final String queueName;
  final String companyId;
  final String companyName;
  final String userId;
  final String ticketNumber;
  final TicketStatus status;
  final int position;
  final int peopleAhead;
  final int estimatedMinutes;
  final int initialPeopleAhead;
  final DateTime createdAt;
  final DateTime? completedAt;
  final TicketPriorityLevel priorityLevel;

  const QueueTicket({
    required this.id,
    required this.queueId,
    required this.queueName,
    required this.companyId,
    required this.companyName,
    required this.userId,
    required this.ticketNumber,
    required this.status,
    required this.position,
    required this.peopleAhead,
    required this.estimatedMinutes,
    required this.initialPeopleAhead,
    required this.createdAt,
    required this.priorityLevel,
    this.completedAt,
  });

  QueueTicket copyWith({
    String? id,
    String? queueId,
    String? queueName,
    String? companyId,
    String? companyName,
    String? userId,
    String? ticketNumber,
    TicketStatus? status,
    int? position,
    int? peopleAhead,
    int? estimatedMinutes,
    int? initialPeopleAhead,
    DateTime? createdAt,
    DateTime? completedAt,
    TicketPriorityLevel? priorityLevel,
  }) =>
      QueueTicket(
        id: id ?? this.id,
        queueId: queueId ?? this.queueId,
        queueName: queueName ?? this.queueName,
        companyId: companyId ?? this.companyId,
        companyName: companyName ?? this.companyName,
        userId: userId ?? this.userId,
        ticketNumber: ticketNumber ?? this.ticketNumber,
        status: status ?? this.status,
        position: position ?? this.position,
        peopleAhead: peopleAhead ?? this.peopleAhead,
        estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
        initialPeopleAhead: initialPeopleAhead ?? this.initialPeopleAhead,
        createdAt: createdAt ?? this.createdAt,
        completedAt: completedAt ?? this.completedAt,
        priorityLevel: priorityLevel ?? this.priorityLevel,
      );

  /// Compatibilité avec les widgets existants.
  int get positionInQueue => peopleAhead;

  /// Compatibilité avec les widgets existants.
  int get estimatedWaitMinutes => estimatedMinutes;

  /// Compatibilité avec les widgets existants.
  String get serviceId => queueId;

  /// Compatibilité avec les widgets existants.
  String get serviceName => queueName;

  bool get isUserTurn => status == TicketStatus.called;

  double get progressRatio {
    if (isUserTurn || status.isTerminal) {
      return 1.0;
    }

    if (initialPeopleAhead <= 0) {
      return 0.0;
    }

    return (1.0 - (peopleAhead / initialPeopleAhead)).clamp(0.0, 1.0);
  }

  int get personsPassed =>
      (initialPeopleAhead - peopleAhead).clamp(0, initialPeopleAhead);

  Duration get elapsedTime => DateTime.now().difference(createdAt);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QueueTicket &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          position == other.position &&
          peopleAhead == other.peopleAhead &&
          estimatedMinutes == other.estimatedMinutes &&
          status == other.status;

  @override
  int get hashCode => Object.hash(
        id,
        position,
        peopleAhead,
        estimatedMinutes,
        status,
      );
}
