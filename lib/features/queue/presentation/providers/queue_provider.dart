import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/data/auth_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../data/company_repository.dart';
import '../../data/queue_repository.dart';
import '../../data/ticket_repository.dart';
import '../../domain/company.dart';
import '../../domain/queue_service.dart';
import '../../domain/queue_ticket.dart';

/// État global de la feature file d'attente startup.
class QueueState {
  final List<Company> companies;
  final List<QueueService> services;
  final List<QueueService> companyQueues;
  final QueueTicket? activeTicket;
  final bool isLoading;
  final bool isRefreshing;
  final String? errorMessage;
  final DateTime? lastRefreshAt;
  final String? selectedCompanyId;
  final TicketPriorityLevel selectedPriorityLevel;

  const QueueState({
    this.companies = const <Company>[],
    this.services = const <QueueService>[],
    this.companyQueues = const <QueueService>[],
    this.activeTicket,
    this.isLoading = false,
    this.isRefreshing = false,
    this.errorMessage,
    this.lastRefreshAt,
    this.selectedCompanyId,
    this.selectedPriorityLevel = TicketPriorityLevel.normal,
  });

  QueueState copyWith({
    List<Company>? companies,
    List<QueueService>? services,
    List<QueueService>? companyQueues,
    QueueTicket? activeTicket,
    bool? isLoading,
    bool? isRefreshing,
    String? errorMessage,
    DateTime? lastRefreshAt,
    String? selectedCompanyId,
    TicketPriorityLevel? selectedPriorityLevel,
    bool clearActiveTicket = false,
    bool clearError = false,
  }) =>
      QueueState(
        companies: companies ?? this.companies,
        services: services ?? this.services,
        companyQueues: companyQueues ?? this.companyQueues,
        activeTicket:
            clearActiveTicket ? null : (activeTicket ?? this.activeTicket),
        isLoading: isLoading ?? this.isLoading,
        isRefreshing: isRefreshing ?? this.isRefreshing,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        lastRefreshAt: lastRefreshAt ?? this.lastRefreshAt,
        selectedCompanyId: selectedCompanyId ?? this.selectedCompanyId,
        selectedPriorityLevel:
            selectedPriorityLevel ?? this.selectedPriorityLevel,
      );

  bool get hasActiveTicket =>
      activeTicket != null && activeTicket!.status.isActive;

  bool get isUserTurn =>
      activeTicket != null && activeTicket!.isUserTurn;
}

/// Gestionnaire d'état temps réel de la file d'attente.
class QueueNotifier extends StateNotifier<QueueState> {
  final Ref _ref;
  final CompanyRepository _companyRepository;
  final QueueRepository _queueRepository;
  final TicketRepository _ticketRepository;
  final AuthService _authService;

  StreamSubscription<List<Company>>? _companiesSubscription;
  StreamSubscription<List<QueueService>>? _servicesSubscription;
  StreamSubscription<QueueTicket?>? _ticketSubscription;
  QueueTicket? _previousTicket;

  QueueNotifier({
    required Ref ref,
    required CompanyRepository companyRepository,
    required QueueRepository queueRepository,
    required TicketRepository ticketRepository,
    required AuthService authService,
  })  : _ref = ref,
        _companyRepository = companyRepository,
        _queueRepository = queueRepository,
        _ticketRepository = ticketRepository,
        _authService = authService,
        super(const QueueState(isLoading: true));

  Future<void> initialize() async {
    _listenCompanies();
    _listenServices();

    final String? firebaseUid = _authService.getCurrentUser()?.uid;
    if (firebaseUid != null) {
      _listenUserTicket(firebaseUid);
    }
  }

  Future<void> loadServices() async {
    state = state.copyWith(
      isRefreshing: true,
      clearError: true,
    );

    try {
      final List<Company> companies = await _companyRepository.getCompanies();
      final String? selectedCompanyId = state.selectedCompanyId ??
          (companies.isNotEmpty ? companies.first.id : null);

      final List<QueueService> services = await _queueRepository
          .watchQueueServices()
          .first;

      final List<QueueService> companyQueues =
          _filterQueuesByCompany(services, selectedCompanyId);

      state = state.copyWith(
        companies: companies,
        services: services,
        companyQueues: companyQueues,
        selectedCompanyId: selectedCompanyId,
        isLoading: false,
        isRefreshing: false,
        lastRefreshAt: DateTime.now(),
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: 'Impossible de charger les files en ce moment.',
      );
    }
  }

  Future<void> selectCompany(String companyId) async {
    state = state.copyWith(
      selectedCompanyId: companyId,
      companyQueues: _filterQueuesByCompany(state.services, companyId),
      clearError: true,
    );

    try {
      final List<QueueService> services =
          _filterQueuesByCompany(state.services, companyId);

      state = state.copyWith(
        companyQueues: services,
        lastRefreshAt: DateTime.now(),
      );
    } catch (error) {
      state = state.copyWith(
        errorMessage: 'Impossible de charger les files de cette entreprise.',
      );
    }
  }

  void selectPriorityLevel(TicketPriorityLevel priorityLevel) =>
      state = state.copyWith(selectedPriorityLevel: priorityLevel);

  Future<void> createTicket(QueueService service) async {
    final String? firebaseUid = _authService.getCurrentUser()?.uid;
    if (firebaseUid == null) {
      state = state.copyWith(
        errorMessage: 'Utilisateur non authentifié.',
      );
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final QueueTicket ticket = await _ticketRepository.createTicket(
        queueId: service.id,
        companyId: service.companyId,
        userId: firebaseUid,
        priorityLevel: state.selectedPriorityLevel,
      );

      _previousTicket = ticket;

      state = state.copyWith(
        activeTicket: ticket,
        isLoading: false,
        lastRefreshAt: DateTime.now(),
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString().replaceFirst('Bad state: ', ''),
      );
    }
  }

  Future<void> refreshPosition() async => loadServices();

  Future<void> cancelActiveTicket() async {
    final QueueTicket? activeTicket = state.activeTicket;
    if (activeTicket == null) {
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await _ticketRepository.updateTicketStatus(
        activeTicket.id,
        TicketStatus.cancelled,
      );

      state = state.copyWith(
        isLoading: false,
        clearActiveTicket: true,
        lastRefreshAt: DateTime.now(),
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Erreur lors de l\'annulation du ticket.',
      );
    }
  }

  Future<void> completeActiveTicket() async {
    final QueueTicket? activeTicket = state.activeTicket;
    if (activeTicket == null) {
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await _ticketRepository.updateTicketStatus(
        activeTicket.id,
        TicketStatus.done,
      );

      state = state.copyWith(
        isLoading: false,
        clearActiveTicket: true,
        lastRefreshAt: DateTime.now(),
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Erreur lors de la clôture du ticket.',
      );
    }
  }

  void _listenCompanies() {
    _companiesSubscription?.cancel();
    _companiesSubscription = _companyRepository.watchCompanies().listen(
      (final companies) {
        final String? selectedCompanyId = state.selectedCompanyId ??
            (companies.isNotEmpty ? companies.first.id : null);

        state = state.copyWith(
          companies: companies,
          selectedCompanyId: selectedCompanyId,
          companyQueues: _filterQueuesByCompany(
            state.services,
            selectedCompanyId,
          ),
          isLoading: false,
          clearError: true,
        );
      },
      onError: (final Object error) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Impossible de récupérer les entreprises.',
        );
      },
    );
  }

  void _listenServices() {
    _servicesSubscription?.cancel();
    _servicesSubscription = _queueRepository.watchQueueServices().listen(
      (final services) {
        state = state.copyWith(
          services: services,
          companyQueues: _filterQueuesByCompany(
            services,
            state.selectedCompanyId,
          ),
          isLoading: false,
          clearError: true,
        );
      },
      onError: (final Object error) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Impossible de récupérer les files disponibles.',
        );
      },
    );
  }

  void _listenUserTicket(String firebaseUid) {
    _ticketSubscription?.cancel();
    _ticketSubscription = _ticketRepository
        .listenUserTicketRealtime(firebaseUid)
        .listen((final ticket) {
      if (ticket == null) {
        final bool hadTicket = state.activeTicket != null;
        state = state.copyWith(
          clearActiveTicket: true,
          clearError: !hadTicket,
          errorMessage:
              hadTicket ? 'Votre ticket n\'est plus disponible.' : null,
          lastRefreshAt: DateTime.now(),
        );
        _previousTicket = null;
        return;
      }

      final notification = _ref
          .read(notificationServiceProvider)
          .buildTicketAlert(
            previousTicket: _previousTicket,
            currentTicket: ticket,
          );

      if (notification != null) {
        _ref.read(notificationProvider.notifier).addNotification(notification);
      }

      _previousTicket = ticket;

      state = state.copyWith(
        activeTicket: ticket,
        lastRefreshAt: DateTime.now(),
        clearError: true,
      );
    });
  }

  List<QueueService> _filterQueuesByCompany(
    List<QueueService> services,
    String? companyId,
  ) {
    if (companyId == null || companyId.isEmpty) {
      return services;
    }

    return services
        .where((final service) => service.companyId == companyId)
        .toList()
      ..sort((final left, final right) => left.name.compareTo(right.name));
  }

  @override
  void dispose() {
    _companiesSubscription?.cancel();
    _servicesSubscription?.cancel();
    _ticketSubscription?.cancel();
    super.dispose();
  }
}

final companyRepositoryProvider = Provider<CompanyRepository>(
  (final ref) => CompanyRepository(
    firestore: ref.read(firestoreProvider),
  ),
);

final queueRepositoryProvider = Provider<QueueRepository>(
  (final ref) => QueueRepository(
    firestore: ref.read(firestoreProvider),
  ),
);

final ticketRepositoryProvider = Provider<TicketRepository>(
  (final ref) => TicketRepository(
    firestore: ref.read(firestoreProvider),
  ),
);

/// Provider principal de la file d'attente.
final queueProvider = StateNotifierProvider<QueueNotifier, QueueState>(
  (final ref) {
    final QueueNotifier notifier = QueueNotifier(
      ref: ref,
      companyRepository: ref.read(companyRepositoryProvider),
      queueRepository: ref.read(queueRepositoryProvider),
      ticketRepository: ref.read(ticketRepositoryProvider),
      authService: ref.read(authServiceProvider),
    );

    unawaited(notifier.initialize());
    return notifier;
  },
);
