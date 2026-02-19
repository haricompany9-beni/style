import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/services/supabase_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/sync_service.dart';
import 'core/router/app_router.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  
  // Initialize services
  try {
    await SupabaseService.initialize();
    await NotificationService.instance.initialize();
    await SyncService.instance.initialize();
  } catch (e) {
    debugPrint('Error initializing services: $e');
  }

  // Run app
  runApp(
    const ProviderScope(
      child: StylisteProApp(),
    ),
  );
}

class StylisteProApp extends StatelessWidget {
  const StylisteProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'StylistePro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFDB2777),
        scaffoldBackgroundColor: const Color(0xFFFAFAFA),
        fontFamily: GoogleFonts.inter().fontFamily,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFDB2777),
          primary: const Color(0xFFDB2777),
          secondary: const Color(0xFF1E1B4B),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFF1E1B4B)),
        ),
        useMaterial3: true,
      ),
      routerConfig: AppRouter.router,
    );
  }
}
