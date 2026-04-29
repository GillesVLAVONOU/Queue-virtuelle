/// Entité représentant une file d'attente d'établissement.
class BusinessQueue {
  final String id;
  final String companyId;
  final String name;
  final int currentTicketNumber;
  final int averageServiceTime;
  final bool isOpen;

  const BusinessQueue({
    required this.id,
    required this.companyId,
    required this.name,
    required this.currentTicketNumber,
    required this.averageServiceTime,
    required this.isOpen,
  });
}
