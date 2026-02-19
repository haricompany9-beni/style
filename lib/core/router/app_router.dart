import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Import des vrais écrans
import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/register_logo_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/clients/presentation/clients_list_screen.dart';
import '../../features/clients/presentation/client_detail_screen.dart';
import '../../features/clients/presentation/new_client_screen.dart';
import '../../features/orders/presentation/orders_list_screen.dart';
import '../../features/orders/presentation/order_detail_screen.dart';
import '../../features/orders/presentation/new_order_screen.dart';
import '../../features/finances/finances_screen.dart';
import '../../features/catalog/catalog_screen.dart';
import '../../features/catalog/catalog_detail_screen.dart';
import '../../features/catalog/new_model_screen.dart';
import '../../features/team/team_screen.dart';
import '../../features/team/new_staff_screen.dart';
import '../../features/team/new_apprentice_screen.dart';
import '../../features/settings/settings_screen.dart';

// Placeholder screens - à implémenter plus tard
// (Catalog, Team, Settings maintenant implémentés)

/// Configuration du routeur de l'application
class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      // Splash
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),

      // Onboarding
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Auth
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/auth/register/logo',
        builder: (context, state) => const RegisterLogoScreen(),
      ),

      // Dashboard (avec bottom nav)
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),

      // Clients
      GoRoute(
        path: '/clients',
        builder: (context, state) => const ClientsListScreen(),
      ),
      GoRoute(
        path: '/clients/new',
        builder: (context, state) => const NewClientScreen(),
      ),
      GoRoute(
        path: '/clients/:id',
        builder: (context, state) => ClientDetailScreen(
          id: state.pathParameters['id']!,
        ),
      ),

      // Orders
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrdersListScreen(),
      ),
      GoRoute(
        path: '/orders/new',
        builder: (context, state) => const NewOrderScreen(),
      ),
      GoRoute(
        path: '/orders/:id',
        builder: (context, state) => OrderDetailScreen(
          id: state.pathParameters['id']!,
        ),
      ),

      // Finances
      GoRoute(
        path: '/finances',
        builder: (context, state) => const FinancesScreen(),
      ),

      // Catalogue
      GoRoute(
        path: '/catalogue',
        builder: (context, state) => const CatalogScreen(),
      ),
      GoRoute(
        path: '/catalogue/new',
        builder: (context, state) => const NewModelScreen(),
      ),
      GoRoute(
        path: '/catalogue/:id',
        builder: (context, state) => CatalogDetailScreen(
          modeleId: state.pathParameters['id']!,
        ),
      ),

      // Team
      GoRoute(
        path: '/team',
        builder: (context, state) => const TeamScreen(),
      ),
      GoRoute(
        path: '/team/new-staff',
        builder: (context, state) => const NewStaffScreen(),
      ),
      GoRoute(
        path: '/team/new-apprentice',
        builder: (context, state) => const NewApprenticeScreen(),
      ),

      // Settings
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],

    // Gestion des erreurs
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Page non trouvée: ${state.matchedLocation}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Retour au Dashboard'),
            ),
          ],
        ),
      ),
    ),
  );
}
