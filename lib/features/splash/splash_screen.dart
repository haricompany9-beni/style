import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/services/local_storage_service.dart';

/// Écran de démarrage avec animations
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Controllers d'animation
  late AnimationController _bgController;
  late AnimationController _logoController;
  late AnimationController _taglineController;
  late AnimationController _exitController;

  // Animations
  late Animation<double> _bgAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _taglineFadeAnimation;
  late Animation<double> _exitAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _startAnimations();
  }

  void _initAnimations() {
    // Phase 1: Background animation (0-0.8s)
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _bgAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bgController, curve: Curves.easeOut),
    );

    // Phase 2: Logo animation (0.6-1.8s)
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _logoScaleAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    // Phase 3: Tagline animation (1.8-2.6s)
    _taglineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _taglineFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _taglineController, curve: Curves.easeOut),
    );

    // Phase finale: Transition vers next screen (2.8s)
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _exitAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeIn),
    );
  }

  void _startAnimations() async {
    // Phase 1: Background fade in (0-0.8s)
    await Future.delayed(const Duration(milliseconds: 100));
    _bgController.forward();

    // Phase 2: Logo apparaît (0.6-1.8s)
    await Future.delayed(const Duration(milliseconds: 500));
    _logoController.forward();

    // Phase 3: Tagline (1.8-2.6s)
    await Future.delayed(const Duration(milliseconds: 1000));
    _taglineController.forward();

    // Wait a bit then navigate (2.8s)
    await Future.delayed(const Duration(milliseconds: 500));

    // Fade out
    _exitController.forward();
    await Future.delayed(const Duration(milliseconds: 200));

    // Navigate based on auth state
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() async {
    final localStorage = LocalStorageService.instance;
    final supabase = SupabaseService.instance;

    // Check if onboarding is completed
    final onboardingCompleted = localStorage.isOnboardingCompleted;

    // Check if user is authenticated
    final isAuthenticated = supabase.isAuthenticated;

    if (!onboardingCompleted) {
      // First time user - go to onboarding
      if (mounted) {
        context.go('/onboarding');
      }
    } else if (isAuthenticated) {
      // User is logged in - go to dashboard
      if (mounted) {
        context.go('/dashboard');
      }
    } else {
      // User needs to login
      if (mounted) {
        context.go('/auth/login');
      }
    }
  }

  @override
  void dispose() {
    _bgController.dispose();
    _logoController.dispose();
    _taglineController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _exitAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 - (_exitAnimation.value * 0.05),
            child: Opacity(
              opacity: _exitAnimation.value,
              child: child,
            ),
          );
        },
        child: AnimatedBuilder(
          animation: _bgAnimation,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.5,
                  colors: [
                    Color.lerp(
                      Colors.white,
                      const Color(0xFFDB2777),
                      _bgAnimation.value,
                    )!,
                    Color.lerp(
                      Colors.white,
                      const Color(0xFF9D174D),
                      _bgAnimation.value,
                    )!,
                  ],
                ),
              ),
              child: child,
            );
          },
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                // Logo
                AnimatedBuilder(
                  animation: _logoScaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _logoScaleAnimation.value,
                      child: Opacity(
                        opacity: _logoFadeAnimation.value,
                        child: child,
                      ),
                    );
                  },
                  child: _buildLogo(),
                ),
                const SizedBox(height: 24),
                // Tagline
                AnimatedBuilder(
                  animation: _taglineFadeAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _taglineFadeAnimation.value * 0.6,
                      child: child,
                    );
                  },
                  child: Text(
                    'Gérez votre atelier avec style',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const Spacer(flex: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Icône ciseaux stylisés
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.content_cut_rounded,
            size: 40,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        // Texte StylistePro
        Text(
          'StylistePro',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}
