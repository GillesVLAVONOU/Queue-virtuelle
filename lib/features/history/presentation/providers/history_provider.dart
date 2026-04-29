import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/history_item.dart';
import '../../data/mock_history_repository.dart';

/// État de l'historique des tickets
class HistoryState {
  final List<HistoryItem> items;
  final bool isLoading;
  final String? errorMessage;

  const HistoryState({
    this.items = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  HistoryState copyWith({
    List<HistoryItem>? items,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) =>
      HistoryState(
        items: items ?? this.items,
        isLoading: isLoading ?? this.isLoading,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );
}

/// Gestionnaire d'état de l'historique
class HistoryNotifier extends StateNotifier<HistoryState> {
  final MockHistoryRepository _repository;

  HistoryNotifier(this._repository) : super(const HistoryState());

  /// Charge l'historique des tickets
  Future<void> loadHistory() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final List<HistoryItem> items = await _repository.getHistory();
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Erreur lors du chargement de l\'historique',
      );
    }
  }

  /// Ajoute un ticket terminé ou annulé à l'historique
  void addItem(HistoryItem item) {
    _repository.addItem(item);
    state = state.copyWith(items: [item, ...state.items]);
  }

  /// Supprime un élément de l'historique
  Future<void> removeItem(String ticketId) async {
    try {
      final List<HistoryItem> updated =
          await _repository.removeHistoryItem(ticketId);
      state = state.copyWith(items: updated);
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Erreur lors de la suppression',
      );
    }
  }
}

/// Provider de l'historique
final historyProvider = StateNotifierProvider<HistoryNotifier, HistoryState>(
  (final ref) => HistoryNotifier(MockHistoryRepository()),
);
