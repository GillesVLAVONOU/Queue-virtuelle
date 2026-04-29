/// Chaînes de texte de l'application.
abstract final class AppStrings {
  static const String navHome = 'Accueil';
  static const String navHistory = 'Historique';
  static const String navNotifications = 'Notifications';
  static const String navProfile = 'Profil';

  static const String homeTitle = 'Queue Virtuelle';
  static const String homeWelcome = 'Bienvenue';
  static const String homeSubtitle =
      'Réservez votre passage dans une file d\'entreprise en temps réel.';
  static const String homeNoActiveTicket = 'Aucun ticket actif';
  static const String homeNoActiveTicketSubtitle =
      'Choisissez une entreprise puis une file pour obtenir votre ticket.';
  static const String homeActiveTicket = 'Ticket en cours';
  static const String homeTakeTicket = 'Prendre un ticket';
  static const String homeServices = 'Files disponibles';

  static const String takeTicketTitle = 'Prendre un ticket';
  static const String takeTicketSubtitle = 'Choisissez une entreprise';
  static const String takeTicketDescription =
      'Sélectionnez un établissement, puis la file la plus adaptée à votre besoin.';
  static const String takeTicketChooseCompany = 'Entreprise';
  static const String takeTicketChooseQueue = 'File d\'attente';
  static const String takeTicketChoosePriority = 'Priorité';
  static const String takeTicketConfirm = 'Confirmer le ticket';
  static const String takeTicketSuccess = 'Ticket créé avec succès !';
  static const String takeTicketNoCompany = 'Aucune entreprise disponible';
  static const String takeTicketNoQueue = 'Aucune file ouverte pour cette entreprise';
  static const String takeTicketPriorityStandard = 'Standard';
  static const String takeTicketPriorityVip = 'VIP';
  static const String takeTicketPriorityUrgency = 'Urgence';

  static const String trackingTitle = 'Suivi de file';
  static const String trackingPosition = 'Position';
  static const String trackingEstimatedTime = 'Temps estimé';
  static const String trackingPeopleBefore = 'Personnes avant vous';
  static const String trackingCompany = 'Entreprise';
  static const String trackingQueue = 'File';
  static const String trackingStatus = 'Statut';
  static const String trackingPriority = 'Priorité';
  static const String trackingYourTurn = 'C\'est votre tour !';
  static const String trackingYourTurnSubtitle = 'Merci de vous présenter immédiatement.';
  static const String trackingCancel = 'Annuler le ticket';
  static const String trackingCancelConfirm =
      'Voulez-vous vraiment annuler ce ticket ?';
  static const String trackingComplete = 'J\'ai été servi';
  static const String trackingLive = 'En direct';
  static const String trackingCreatedAt = 'Ticket pris à';
  static const String trackingElapsed = 'Temps écoulé';
  static const String trackingService = 'Service';
  static const String trackingGuichet = 'Guichet';
  static const String trackingProgress = 'Progression';
  static const String trackingStepWaiting = 'En attente';
  static const String trackingStepApproaching = 'Tour proche';
  static const String trackingStepServing = 'Appelé';
  static const String trackingStepDone = 'Terminé';
  static const String trackingEmptySubtitle =
      'Votre ticket apparaîtra ici dès qu\'une file sera rejointe.';

  static const String historyTitle = 'Historique';
  static const String historyEmpty = 'Aucun ticket dans l\'historique';
  static const String historyEmptySubtitle =
      'Vos tickets passés apparaîtront ici';

  static const String notificationsTitle = 'Notifications';
  static const String notificationsEmpty = 'Aucune notification';
  static const String notificationsEmptySubtitle =
      'Vous recevrez des alertes quand votre tour approche';
  static const String notificationsMarkAllRead = 'Tout marquer comme lu';

  static const String profileTitle = 'Profil';
  static const String profileTotalTickets = 'Tickets total';
  static const String profileEditProfile = 'Modifier le profil';
  static const String profileSettings = 'Paramètres';
  static const String profileLogout = 'Se déconnecter';
  static const String profileAbout = 'À propos';
  static const String profileMemberSince = 'Membre depuis';
  static const String profileFullName = 'Nom complet';
  static const String profileEmail = 'Email';
  static const String profilePhone = 'Téléphone';
  static const String profileNoAccount = 'Aucun compte';
  static const String profileNoAccountSubtitle =
      'Créez votre profil pour commencer';
  static const String profileCreate = 'Créer mon profil';
  static const String profileFirstName = 'Prénom';
  static const String profileLastName = 'Nom';
  static const String profileCreateTitle = 'Nouveau profil';
  static const String profileCreated = 'Profil créé avec succès !';

  static const String statusWaiting = 'En attente';
  static const String statusInProgress = 'Appelé';
  static const String statusCompleted = 'Terminé';
  static const String statusCancelled = 'Annulé';

  static const String minutes = 'min';
  static const String cancel = 'Annuler';
  static const String confirm = 'Confirmer';
  static const String retry = 'Réessayer';
  static const String loading = 'Chargement...';
  static const String position = 'Position';
  static const String waitLabel = 'Attente';
  static const String now = 'Maintenant';
  static const String yourTurnShort = 'Votre tour';
  static const String yourTurnExclaim = 'Votre tour !';
  static const String ticketNumber = 'Numéro';
  static const String waitDurationPrefix = 'Temps d\'attente';
}
