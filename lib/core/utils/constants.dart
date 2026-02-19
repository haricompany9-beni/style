/// Constantes globales de l'application StylistePro
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'StylistePro';
  static const String appVersion = '1.0.0';

  // Supabase Tables
  static const String ateliersTable = 'ateliers';
  static const String clientsTable = 'clients';
  static const String commandesTable = 'commandes';
  static const String paiementsTable = 'paiements';
  static const String staffTable = 'staff';
  static const String apprentisTable = 'apprentis';
  static const String catalogueTable = 'catalogue';

  // Hive Boxes
  static const String clientsBox = 'clients';
  static const String commandesBox = 'commandes';
  static const String paiementsBox = 'paiements';
  static const String pendingSyncBox = 'pending_sync';
  static const String settingsBox = 'settings';

  // Storage Keys
  static const String onboardingCompletedKey = 'onboarding_completed';
  static const String userTokenKey = 'user_token';
  static const String atelierIdKey = 'atelier_id';
  static const String languageKey = 'language';
  static const String themeKey = 'theme';

  // Statuts Commande
  static const String statutEnAttente = 'en_attente';
  static const String statutEnCours = 'en_cours';
  static const String statutPret = 'pret';
  static const String statutLivre = 'livre';

  // Plans
  static const String planStandard = 'standard';
  static const String planPro = 'pro';

  // Méthodes de Paiement
  static const String methodeCash = 'cash';
  static const String methodeMTN = 'mtn';
  static const String methodeOrange = 'orange';
  static const String methodeWave = 'wave';
  static const String methodeBancaire = 'bancaire';

  // Roles Staff
  static const String roleGerant = 'gerant';
  static const String roleEmploye = 'employe';
  static const String roleApprenti = 'apprenti';

  // Pays
  static const List<Map<String, String>> pays = [
    {'code': 'BJ', 'nom': 'Bénin'},
    {'code': 'TG', 'nom': 'Togo'},
    {'code': 'CI', 'nom': 'Côte d\'Ivoire'},
    {'code': 'SN', 'nom': 'Sénégal'},
    {'code': 'BF', 'nom': 'Burkina Faso'},
    {'code': 'ML', 'nom': 'Mali'},
    {'code': 'NE', 'nom': 'Niger'},
    {'code': 'GH', 'nom': 'Ghana'},
    {'code': 'NG', 'nom': 'Nigeria'},
    {'code': 'CM', 'nom': 'Cameroun'},
  ];

  // Catégories Vêtements
  static const List<String> categories = [
    'Robe',
    'Costume',
    'Pantalon',
    'Chemise',
    'Boubou',
    'Kaftan',
    'Ensemble',
    'Jupe',
    'Veste',
    'Autre',
  ];

  // Mesures Standards
  static const List<String> mesuresStandards = [
    'epaule',
    'poitrine',
    'taille',
    'hanches',
    'longueur_robe',
    'longueur_pantalon',
    'longueur_bras',
    'tour_cuisses',
    'tour_cou',
    'tour_poignet',
  ];

  // Langues
  static const String langFr = 'fr';
  static const String langEn = 'en';

  // Limites
  static const int maxPhotosPerOrder = 10;
  static const int maxPhotosPerCatalogue = 5;
  static const int maxFileSize = 5 * 1024 * 1024; // 5MB

  // Durées Animation
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Sync
  static const Duration syncInterval = Duration(minutes: 5);
  static const int maxRetryAttempts = 3;
}
