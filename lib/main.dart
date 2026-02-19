import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/services/supabase_service.dart';
import 'core/services/local_storage_service.dart';
import 'core/services/connectivity_service.dart';
import 'core/services/notification_service.dart';

void main() async {
  // Assure que Flutter est initialisé
  WidgetsFlutterBinding.ensureInitialized();

  // Configure l'orientation (portrait uniquement)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configure la barre de statut
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialise les services
  await _initializeServices();

  // Lance l'application
  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}

/// Initialise tous les services de l'application
Future<void> _initializeServices() async {
  try {
    debugPrint('🚀 Initialisation des services StylistePro...');

    // 1. Stockage local (Hive)
    debugPrint('📦 Initialisation Hive...');
    await LocalStorageService.initialize();

    // 2. Supabase
    debugPrint('☁️ Initialisation Supabase...');
    try {
      await SupabaseService.initialize();
    } catch (e) {
      debugPrint('⚠️ Supabase non configuré: $e');
      debugPrint('💡 Créez un fichier .env avec SUPABASE_URL et SUPABASE_ANON_KEY');
    }

    // 3. Connectivité
    debugPrint('📡 Initialisation service de connectivité...');
    await ConnectivityService.instance.initialize();

    // 4. Notifications
    debugPrint('🔔 Initialisation notifications...');
    await NotificationService.instance.initialize();
    await NotificationService.instance.requestPermission();

    debugPrint('✅ Tous les services sont initialisés');
  } catch (e, stackTrace) {
    debugPrint('❌ Erreur lors de l\'initialisation: $e');
    debugPrint('Stack trace: $stackTrace');
  }
}
