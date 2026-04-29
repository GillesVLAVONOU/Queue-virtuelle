import '../domain/history_item.dart';

/// Repository in-memory pour l'historique des tickets
class MockHistoryRepository {
  final List<HistoryItem> _items = [];

  /// Récupère l'historique complet des tickets
  Future<List<HistoryItem>> getHistory() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_items);
  }

  /// Ajoute un élément à l'historique (en tête de liste)
  void addItem(HistoryItem item) => _items.insert(0, item);

  /// Supprime un élément de l'historique
  Future<List<HistoryItem>> removeHistoryItem(String ticketId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _items.removeWhere((final item) => item.ticket.id == ticketId);
    return List.unmodifiable(_items);
  }
}
