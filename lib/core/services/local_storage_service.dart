import 'package:hive_flutter/hive_flutter.dart';
import '../utils/constants.dart';

/// Service de stockage local avec Hive
class LocalStorageService {
  static LocalStorageService? _instance;
  static LocalStorageService get instance => _instance ??= LocalStorageService._();
  
  LocalStorageService._();

  late Box<dynamic> _clientsBox;
  late Box<dynamic> _commandesBox;
  late Box<dynamic> _paiementsBox;
  late Box<dynamic> _pendingSyncBox;
  late Box<dynamic> _settingsBox;

  /// Initialise Hive et ouvre les boîtes
  static Future<void> initialize() async {
    await Hive.initFlutter();
    
    final instance = LocalStorageService.instance;
    instance._clientsBox = await Hive.openBox(AppConstants.clientsBox);
    instance._commandesBox = await Hive.openBox(AppConstants.commandesBox);
    instance._paiementsBox = await Hive.openBox(AppConstants.paiementsBox);
    instance._pendingSyncBox = await Hive.openBox(AppConstants.pendingSyncBox);
    instance._settingsBox = await Hive.openBox(AppConstants.settingsBox);
  }

  // ============ CLIENTS ============

  /// Sauvegarde un client localement
  Future<void> saveClient(Map<String, dynamic> client) async {
    await _clientsBox.put(client['id'], client);
  }

  /// Obtient un client par ID
  Map<String, dynamic>? getClient(String id) {
    final data = _clientsBox.get(id);
    return data != null ? Map<String, dynamic>.from(data) : null;
  }

  /// Obtient tous les clients
  List<Map<String, dynamic>> getAllClients() {
    return _clientsBox.values
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  /// Supprime un client
  Future<void> deleteClient(String id) async {
    await _clientsBox.delete(id);
  }

  /// Met à jour un client
  Future<void> updateClient(String id, Map<String, dynamic> data) async {
    final existing = getClient(id);
    if (existing != null) {
      final updated = {...existing, ...data};
      await _clientsBox.put(id, updated);
    }
  }

  // ============ COMMANDES ============

  /// Sauvegarde une commande localement
  Future<void> saveCommande(Map<String, dynamic> commande) async {
    await _commandesBox.put(commande['id'], commande);
  }

  /// Obtient une commande par ID
  Map<String, dynamic>? getCommande(String id) {
    final data = _commandesBox.get(id);
    return data != null ? Map<String, dynamic>.from(data) : null;
  }

  /// Obtient toutes les commandes
  List<Map<String, dynamic>> getAllCommandes() {
    return _commandesBox.values
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  /// Supprime une commande
  Future<void> deleteCommande(String id) async {
    await _commandesBox.delete(id);
  }

  /// Met à jour une commande
  Future<void> updateCommande(String id, Map<String, dynamic> data) async {
    final existing = getCommande(id);
    if (existing != null) {
      final updated = {...existing, ...data};
      await _commandesBox.put(id, updated);
    }
  }

  // ============ PAIEMENTS ============

  /// Sauvegarde un paiement localement
  Future<void> savePaiement(Map<String, dynamic> paiement) async {
    await _paiementsBox.put(paiement['id'], paiement);
  }

  /// Obtient un paiement par ID
  Map<String, dynamic>? getPaiement(String id) {
    final data = _paiementsBox.get(id);
    return data != null ? Map<String, dynamic>.from(data) : null;
  }

  /// Obtient tous les paiements
  List<Map<String, dynamic>> getAllPaiements() {
    return _paiementsBox.values
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  /// Obtient les paiements d'une commande
  List<Map<String, dynamic>> getPaiementsByCommande(String commandeId) {
    return getAllPaiements()
        .where((p) => p['commande_id'] == commandeId)
        .toList();
  }

  // ============ SYNC PENDING ============

  /// Ajoute une opération en attente de sync
  Future<void> addPendingSync(Map<String, dynamic> operation) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    await _pendingSyncBox.put(id, {
      ...operation,
      'id': id,
      'timestamp': DateTime.now().toIso8601String(),
      'retries': 0,
    });
  }

  /// Obtient toutes les opérations en attente
  List<Map<String, dynamic>> getPendingSync() {
    return _pendingSyncBox.values
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList()
      ..sort((a, b) => a['timestamp'].compareTo(b['timestamp']));
  }

  /// Supprime une opération après sync réussi
  Future<void> removePendingSync(String id) async {
    await _pendingSyncBox.delete(id);
  }

  /// Incrémente le compteur de retry
  Future<void> incrementRetry(String id) async {
    final operation = _pendingSyncBox.get(id);
    if (operation != null) {
      final updated = Map<String, dynamic>.from(operation as Map);
      updated['retries'] = (updated['retries'] ?? 0) + 1;
      await _pendingSyncBox.put(id, updated);
    }
  }

  /// Vide la queue de sync
  Future<void> clearPendingSync() async {
    await _pendingSyncBox.clear();
  }

  // ============ SETTINGS ============

  /// Sauvegarde un paramètre
  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  /// Obtient un paramètre
  T? getSetting<T>(String key, {T? defaultValue}) {
    final value = _settingsBox.get(key, defaultValue: defaultValue);
    return value as T?;
  }

  /// Supprime un paramètre
  Future<void> deleteSetting(String key) async {
    await _settingsBox.delete(key);
  }

  /// Vérifie si l'onboarding est complété
  bool get isOnboardingCompleted {
    return getSetting<bool>(
      AppConstants.onboardingCompletedKey,
      defaultValue: false,
    )!;
  }

  /// Marque l'onboarding comme complété
  Future<void> completeOnboarding() async {
    await saveSetting(AppConstants.onboardingCompletedKey, true);
  }

  /// Obtient l'ID de l'atelier
  String? get atelierId {
    return getSetting<String>(AppConstants.atelierIdKey);
  }

  /// Sauvegarde l'ID de l'atelier
  Future<void> saveAtelierId(String id) async {
    await saveSetting(AppConstants.atelierIdKey, id);
  }

  /// Obtient la langue
  String get language {
    return getSetting<String>(
      AppConstants.languageKey,
      defaultValue: AppConstants.langFr,
    )!;
  }

  /// Sauvegarde la langue
  Future<void> saveLanguage(String lang) async {
    await saveSetting(AppConstants.languageKey, lang);
  }

  // ============ STATISTIQUES LOCALES ============

  /// Compte le nombre de clients
  int get clientsCount => _clientsBox.length;

  /// Compte le nombre de commandes
  int get commandesCount => _commandesBox.length;

  /// Compte le nombre de paiements
  int get paiementsCount => _paiementsBox.length;

  /// Compte le nombre d'opérations en attente
  int get pendingSyncCount => _pendingSyncBox.length;

  // ============ CLEAR DATA ============

  /// Efface toutes les données locales
  Future<void> clearAllData() async {
    await _clientsBox.clear();
    await _commandesBox.clear();
    await _paiementsBox.clear();
    await _pendingSyncBox.clear();
  }

  /// Efface uniquement les settings (logout)
  Future<void> clearSettings() async {
    await _settingsBox.clear();
  }

  /// Ferme toutes les boîtes
  Future<void> closeAll() async {
    await _clientsBox.close();
    await _commandesBox.close();
    await _paiementsBox.close();
    await _pendingSyncBox.close();
    await _settingsBox.close();
  }
}
