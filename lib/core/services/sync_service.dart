import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:google_fonts/google_fonts.dart';
import 'supabase_service.dart';

/// Opération en attente de synchronisation
class PendingOperation {
  final String id;
  final String type; // 'create', 'update', 'delete'
  final String table;
  final Map<String, dynamic> data;
  final DateTime timestamp;

  PendingOperation({
    required this.id,
    required this.type,
    required this.table,
    required this.data,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'table': table,
    'data': data,
    'timestamp': timestamp.toIso8601String(),
  };

  factory PendingOperation.fromJson(Map<String, dynamic> json) {
    return PendingOperation(
      id: json['id'] as String,
      type: json['type'] as String,
      table: json['table'] as String,
      data: Map<String, dynamic>.from(json['data'] as Map),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

/// Service de synchronisation offline-first
class SyncService {
  static final SyncService instance = SyncService._();
  SyncService._();

  static const String _pendingOpsBoxName = 'pending_operations';
  Box<Map>? _pendingOpsBox;
  
  final Connectivity _connectivity = Connectivity();
  bool _isOnline = true;
  bool _isSyncing = false;

  /// Stream de l'état de connexion
  Stream<bool> get connectionStream => _connectivity.onConnectivityChanged.map((result) {
    return result != ConnectivityResult.none;
  });

  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;

  /// Initialise le service
  Future<void> initialize() async {
    try {
      // Open Hive box
      _pendingOpsBox = await Hive.openBox<Map>(_pendingOpsBoxName);

      // Check initial connectivity
      final result = await _connectivity.checkConnectivity();
      _isOnline = result != ConnectivityResult.none;

      // Listen to connectivity changes
      _connectivity.onConnectivityChanged.listen((result) async {
        final wasOffline = !_isOnline;
        _isOnline = result != ConnectivityResult.none;

        // If back online, sync pending operations
        if (wasOffline && _isOnline) {
          debugPrint('Back online - syncing pending operations');
          await syncPendingOperations();
        }
      });

      debugPrint('SyncService initialized. Online: $_isOnline');
    } catch (e) {
      debugPrint('Error initializing SyncService: $e');
    }
  }

  /// Ajoute une opération locale et sync si possible
  Future<bool> addOperation({
    required String type,
    required String table,
    required Map<String, dynamic> data,
  }) async {
    try {
      final operation = PendingOperation(
        id: const Uuid().v4(),
        type: type,
        table: table,
        data: data,
        timestamp: DateTime.now(),
      );

      // Save to pending operations
      await _pendingOpsBox?.put(operation.id, operation.toJson());

      // Try to sync immediately if online
      if (_isOnline) {
        return await _executeOperation(operation);
      }

      return true;
    } catch (e) {
      debugPrint('Error adding operation: $e');
      return false;
    }
  }

  /// Synchronise toutes les opérations en attente
  Future<void> syncPendingOperations() async {
    if (_isSyncing || !_isOnline) return;

    _isSyncing = true;

    try {
      final pendingOps = _pendingOpsBox?.values.toList() ?? [];
      
      if (pendingOps.isEmpty) {
        debugPrint('No pending operations to sync');
        _isSyncing = false;
        return;
      }

      debugPrint('Syncing ${pendingOps.length} pending operations');

      for (final opJson in pendingOps) {
        try {
          final operation = PendingOperation.fromJson(Map<String, dynamic>.from(opJson));
          final success = await _executeOperation(operation);

          if (success) {
            // Remove from pending operations
            await _pendingOpsBox?.delete(operation.id);
            debugPrint('Successfully synced operation ${operation.id}');
          } else {
            debugPrint('Failed to sync operation ${operation.id}, will retry later');
          }
        } catch (e) {
          debugPrint('Error syncing operation: $e');
        }
      }

      debugPrint('Sync completed');
    } finally {
      _isSyncing = false;
    }
  }

  /// Exécute une opération sur Supabase
  Future<bool> _executeOperation(PendingOperation operation) async {
    try {
      switch (operation.type) {
        case 'create':
          await SupabaseService.instance.insert(operation.table, operation.data);
          break;
        case 'update':
          final id = operation.data['id'] as String;
          final updateData = Map<String, dynamic>.from(operation.data);
          updateData.remove('id');
          await SupabaseService.instance.update(operation.table, id, updateData);
          break;
        case 'delete':
          final id = operation.data['id'] as String;
          await SupabaseService.instance.delete(operation.table, id);
          break;
        default:
          debugPrint('Unknown operation type: ${operation.type}');
          return false;
      }
      return true;
    } catch (e) {
      debugPrint('Error executing operation: $e');
      return false;
    }
  }

  /// Récupère le nombre d'opérations en attente
  int getPendingOperationsCount() {
    return _pendingOpsBox?.length ?? 0;
  }

  /// Vide toutes les opérations en attente (utiliser avec précaution)
  Future<void> clearPendingOperations() async {
    await _pendingOpsBox?.clear();
  }
}
