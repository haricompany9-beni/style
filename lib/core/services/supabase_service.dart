import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Service singleton pour gérer Supabase
class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance => _instance ??= SupabaseService._();
  
  SupabaseService._();

  SupabaseClient get client => Supabase.instance.client;
  
  /// Initialise Supabase
  static Future<void> initialize() async {
    try {
      await dotenv.load(fileName: '.env');
      
      final url = dotenv.env['SUPABASE_URL'];
      final anonKey = dotenv.env['SUPABASE_ANON_KEY'];

      if (url == null || anonKey == null) {
        throw Exception(
          'SUPABASE_URL et SUPABASE_ANON_KEY doivent être définis dans .env',
        );
      }

      await Supabase.initialize(
        url: url,
        anonKey: anonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );

      debugPrint('✅ Supabase initialisé avec succès');
    } catch (e) {
      debugPrint('❌ Erreur initialisation Supabase: $e');
      rethrow;
    }
  }

  // ============ AUTH ============

  /// Inscription d'un nouvel utilisateur
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? metadata,
  }) async {
    return await client.auth.signUp(
      email: email,
      password: password,
      data: metadata,
    );
  }

  /// Connexion
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Déconnexion
  Future<void> signOut() async {
    await client.auth.signOut();
  }

  /// Obtient l'utilisateur actuel
  User? getCurrentUser() {
    return client.auth.currentUser;
  }

  /// Stream de l'état d'authentification
  Stream<AuthState> get authStateChanges {
    return client.auth.onAuthStateChange;
  }

  /// Vérifie si l'utilisateur est connecté
  bool get isAuthenticated {
    return client.auth.currentUser != null;
  }

  /// Réinitialisation de mot de passe
  Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }

  /// Mise à jour du mot de passe
  Future<UserResponse> updatePassword(String newPassword) async {
    return await client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  // ============ STORAGE ============

  /// Upload un fichier (image, pdf, etc.)
  Future<String> uploadFile({
    required String bucket,
    required String path,
    required File file,
  }) async {
    final fileExt = file.path.split('.').last;
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
    final filePath = '$path/$fileName';

    await client.storage.from(bucket).upload(
      filePath,
      file,
      fileOptions: const FileOptions(upsert: true),
    );

    return client.storage.from(bucket).getPublicUrl(filePath);
  }

  /// Supprime un fichier
  Future<void> deleteFile({
    required String bucket,
    required String path,
  }) async {
    await client.storage.from(bucket).remove([path]);
  }

  /// Obtient l'URL publique d'un fichier
  String getPublicUrl(String bucket, String path) {
    return client.storage.from(bucket).getPublicUrl(path);
  }

  // ============ DATABASE - GENERIQUE ============

  /// Select avec filtres
  PostgrestFilterBuilder<List<Map<String, dynamic>>> select(
    String table, {
    String columns = '*',
  }) {
    return client.from(table).select(columns);
  }

  /// Insert
  Future<List<Map<String, dynamic>>> insert(
    String table,
    Map<String, dynamic> data,
  ) async {
    return await client.from(table).insert(data).select();
  }

  /// Update
  Future<List<Map<String, dynamic>>> update(
    String table,
    String id,
    Map<String, dynamic> data,
  ) async {
    return await client.from(table).update(data).eq('id', id).select();
  }

  /// Delete
  Future<void> delete(String table, String id) async {
    await client.from(table).delete().eq('id', id);
  }

  // ============ ATELIER ============

  /// Crée un nouvel atelier
  Future<Map<String, dynamic>> createAtelier(Map<String, dynamic> data) async {
    final result = await insert('ateliers', {
      ...data,
      'owner_id': getCurrentUser()?.id,
    });
    return result.first;
  }

  /// Obtient l'atelier de l'utilisateur connecté
  Future<Map<String, dynamic>?> getMyAtelier() async {
    final userId = getCurrentUser()?.id;
    if (userId == null) return null;

    final result = await select('ateliers')
        .eq('owner_id', userId)
        .single();
    return result;
  }

  /// Met à jour l'atelier
  Future<Map<String, dynamic>> updateAtelier(
    String atelierId,
    Map<String, dynamic> data,
  ) async {
    final result = await update('ateliers', atelierId, data);
    return result.first;
  }

  // ============ CLIENTS ============

  /// Liste les clients d'un atelier
  Stream<List<Map<String, dynamic>>> getClients(String atelierId) {
    return select('clients')
        .eq('atelier_id', atelierId)
        .order('created_at', ascending: false)
        .asStream();
  }

  /// Crée un client
  Future<Map<String, dynamic>> createClient(Map<String, dynamic> data) async {
    final result = await insert('clients', data);
    return result.first;
  }

  /// Met à jour un client
  Future<Map<String, dynamic>> updateClient(
    String clientId,
    Map<String, dynamic> data,
  ) async {
    final result = await update('clients', clientId, data);
    return result.first;
  }

  /// Supprime un client
  Future<void> deleteClient(String clientId) async {
    await delete('clients', clientId);
  }

  // ============ COMMANDES ============

  /// Liste les commandes d'un atelier
  Stream<List<Map<String, dynamic>>> getCommandes(String atelierId) {
    return select('commandes', columns: '*, clients(*)')
        .eq('atelier_id', atelierId)
        .order('created_at', ascending: false)
        .asStream();
  }

  /// Crée une commande
  Future<Map<String, dynamic>> createCommande(Map<String, dynamic> data) async {
    final result = await insert('commandes', data);
    return result.first;
  }

  /// Met à jour une commande
  Future<Map<String, dynamic>> updateCommande(
    String commandeId,
    Map<String, dynamic> data,
  ) async {
    final result = await update('commandes', commandeId, data);
    return result.first;
  }

  /// Supprime une commande
  Future<void> deleteCommande(String commandeId) async {
    await delete('commandes', commandeId);
  }

  // ============ PAIEMENTS ============

  /// Liste les paiements d'une commande
  Stream<List<Map<String, dynamic>>> getPaiements(String commandeId) {
    return select('paiements')
        .eq('commande_id', commandeId)
        .order('created_at', ascending: false)
        .asStream();
  }

  /// Crée un paiement
  Future<Map<String, dynamic>> createPaiement(Map<String, dynamic> data) async {
    final result = await insert('paiements', data);
    return result.first;
  }

  // ============ STATISTIQUES ============

  /// Statistiques financières d'un atelier
  Future<Map<String, dynamic>> getFinanceStats(
    String atelierId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    var query = select('paiements', columns: 'montant, created_at')
        .eq('atelier_id', atelierId);

    if (startDate != null) {
      query = query.gte('created_at', startDate.toIso8601String());
    }
    if (endDate != null) {
      query = query.lte('created_at', endDate.toIso8601String());
    }

    final paiements = await query;

    double total = 0;
    for (final p in paiements) {
      total += (p['montant'] as num).toDouble();
    }

    return {
      'total': total,
      'count': paiements.length,
      'paiements': paiements,
    };
  }
}
