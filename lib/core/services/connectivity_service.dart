import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'supabase_service.dart';
import 'local_storage_service.dart';
import '../utils/constants.dart';

/// Service de gestion de la connectivité et synchronisation
class ConnectivityService {
  static ConnectivityService? _instance;
  static ConnectivityService get instance => _instance ??= ConnectivityService._();
  
  ConnectivityService._();

  final _connectivity = Connectivity();
  final _supabase = SupabaseService.instance;
  final _localStorage = LocalStorageService.instance;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _syncTimer;

  bool _isOnline = false;
  bool get isOnline => _isOnline;

  final _onlineController = StreamController<bool>.broadcast();
  Stream<bool> get onlineStream => _onlineController.stream;

  /// Initialise le service et démarre l'écoute
  Future<void> initialize() async {
    // Vérifie l'état initial
    await _checkConnectivity();

    // Écoute les changements de connectivité
    _subscription = _connectivity.onConnectivityChanged.listen(_updateConnectivity);

    // Démarre la synchronisation périodique si en ligne
    if (_isOnline) {
      _startPeriodicSync();
    }
  }

  /// Vérifie l'état de connectivité
  Future<void> _checkConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _updateConnectivity(result);
    } catch (e) {
      debugPrint('Erreur vérification connectivité: $e');
      _isOnline = false;
    }
  }

  /// Met à jour l'état de connectivité
  void _updateConnectivity(List<ConnectivityResult> results) {
    final wasOnline = _isOnline;
    
    // Considéré en ligne si wifi, mobile ou ethernet
    _isOnline = results.any((result) => 
      result == ConnectivityResult.wifi ||
      result == ConnectivityResult.mobile ||
      result == ConnectivityResult.ethernet
    );

    _onlineController.add(_isOnline);

    debugPrint('📡 Connectivité: ${_isOnline ? 'EN LIGNE' : 'HORS LIGNE'}');

    // Si on vient de passer en ligne, synchroniser
    if (_isOnline && !wasOnline) {
      syncPendingData();
      _startPeriodicSync();
    } else if (!_isOnline) {
      _stopPeriodicSync();
    }
  }

  /// Démarre la synchronisation périodique
  void _startPeriodicSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(AppConstants.syncInterval, (_) {
      syncPendingData();
    });
  }

  /// Arrête la synchronisation périodique
  void _stopPeriodicSync() {
    _syncTimer?.cancel();
  }

  /// Synchronise les données en attente
  Future<void> syncPendingData() async {
    if (!_isOnline) {
      debugPrint('⚠️ Sync impossible: hors ligne');
      return;
    }

    final pending = _localStorage.getPendingSync();
    if (pending.isEmpty) {
      debugPrint('✅ Rien à synchroniser');
      return;
    }

    debugPrint('🔄 Synchronisation de ${pending.length} opération(s)...');

    for (final operation in pending) {
      try {
        await _syncOperation(operation);
        await _localStorage.removePendingSync(operation['id']);
        debugPrint('✅ Opération ${operation['id']} synchronisée');
      } catch (e) {
        debugPrint('❌ Erreur sync ${operation['id']}: $e');
        
        // Incrémente le compteur de retry
        await _localStorage.incrementRetry(operation['id']);
        
        // Si trop de tentatives, abandonner
        if (operation['retries'] >= AppConstants.maxRetryAttempts) {
          debugPrint('⚠️ Abandon après ${operation['retries']} tentatives');
          await _localStorage.removePendingSync(operation['id']);
        }
      }
    }
  }

  /// Synchronise une opération spécifique
  Future<void> _syncOperation(Map<String, dynamic> operation) async {
    final type = operation['type'] as String;
    final table = operation['table'] as String;
    final data = operation['data'] as Map<String, dynamic>;

    switch (type) {
      case 'insert':
        await _supabase.insert(table, data);
        break;

      case 'update':
        final id = operation['id'] as String;
        await _supabase.update(table, id, data);
        break;

      case 'delete':
        final id = operation['id'] as String;
        await _supabase.delete(table, id);
        break;

      default:
        throw Exception('Type d\'opération inconnu: $type');
    }
  }

  /// Ajoute une opération à synchroniser plus tard
  Future<void> queueOperation({
    required String type,
    required String table,
    required Map<String, dynamic> data,
    String? id,
  }) async {
    await _localStorage.addPendingSync({
      'type': type,
      'table': table,
      'data': data,
      if (id != null) 'id': id,
    });

    debugPrint('📝 Opération mise en queue: $type sur $table');

    // Essayer de synchroniser immédiatement si en ligne
    if (_isOnline) {
      syncPendingData();
    }
  }

  /// Crée un client (en ligne ou hors ligne)
  Future<Map<String, dynamic>> createClient(Map<String, dynamic> data) async {
    // Génère un ID temporaire si nécessaire
    final id = data['id'] ?? DateTime.now().millisecondsSinceEpoch.toString();
    final clientData = {...data, 'id': id};

    // Sauvegarde locale immédiate
    await _localStorage.saveClient(clientData);

    // Si en ligne, synchronise avec Supabase
    if (_isOnline) {
      try {
        final result = await _supabase.createClient(clientData);
        // Met à jour avec l'ID de Supabase si différent
        await _localStorage.saveClient(result);
        return result;
      } catch (e) {
        debugPrint('Erreur création client en ligne: $e');
        // Queue pour sync plus tard
        await queueOperation(type: 'insert', table: 'clients', data: clientData);
      }
    } else {
      // Queue pour sync plus tard
      await queueOperation(type: 'insert', table: 'clients', data: clientData);
    }

    return clientData;
  }

  /// Met à jour un client (en ligne ou hors ligne)
  Future<Map<String, dynamic>> updateClient(
    String id,
    Map<String, dynamic> data,
  ) async {
    // Mise à jour locale immédiate
    await _localStorage.updateClient(id, data);

    // Si en ligne, synchronise avec Supabase
    if (_isOnline) {
      try {
        return await _supabase.updateClient(id, data);
      } catch (e) {
        debugPrint('Erreur update client en ligne: $e');
        // Queue pour sync plus tard
        await queueOperation(
          type: 'update',
          table: 'clients',
          data: data,
          id: id,
        );
      }
    } else {
      // Queue pour sync plus tard
      await queueOperation(
        type: 'update',
        table: 'clients',
        data: data,
        id: id,
      );
    }

    return {...data, 'id': id};
  }

  /// Dispose des ressources
  void dispose() {
    _subscription?.cancel();
    _syncTimer?.cancel();
    _onlineController.close();
  }
}
