import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/services/local_storage_service.dart';

/// Écran d'onboarding avec 3 slides
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _completeOnboarding() async {
    // Mark onboarding as completed
    await LocalStorageService.instance.completeOnboarding();

    if (mounted) {
      // Navigate to auth
      context.go('/auth/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFDF2F8), // Pink-50
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextButton(
                    onPressed: _completeOnboarding,
                    child: Text(
                      'Passer',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ),
              ),

              // PageView with slides
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: 3,
                  itemBuilder: (context, index) {
                    return _OnboardingSlide(
                      page: index,
                      controller: _pageController,
                    );
                  },
                ),
              ),

              // Bottom section
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Page indicator
                    SmoothPageIndicator(
                      controller: _pageController,
                      count: 3,
                      effect: ExpandingDotsEffect(
                        activeDotColor: const Color(0xFFDB2777),
                        dotColor: const Color(0xFFE5E7EB),
                        dotHeight: 8,
                        dotWidth: 8,
                        activeDotWidth: 24,
                        expansionFactor: 3,
                        spacing: 8,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Button
                    if (_currentPage < 2)
                      _buildPrimaryButton(
                        text: 'Suivant',
                        onPressed: _nextPage,
                      )
                    else
                      Column(
                        children: [
                          _buildPrimaryButton(
                            text: 'Commencer',
                            onPressed: _completeOnboarding,
                          ),
                          const SizedBox(height: 12),
                          _buildGhostButton(
                            text: "J'ai déjà un compte",
                            onPressed: () => context.go('/auth/login'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFDB2777),
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: const Color(0xFFDB2777).withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
    );
  }

  Widget _buildGhostButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFFDB2777),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Widget pour chaque slide d'onboarding
class _OnboardingSlide extends StatelessWidget {
  final int page;
  final PageController controller;

  const _OnboardingSlide({
    required this.page,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration avec parallax
          AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              double value = 0.0;
              if (controller.position.haveDimensions) {
                value = controller.page! - page;
                value = (value * 0.3).clamp(-1.0, 1.0);
              }
              return Transform.translate(
                offset: Offset(value * 50, 0),
                child: child,
              );
            },
            child: _buildIllustration(),
          ),
          const SizedBox(height: 48),

          // Title
          Text(
            _getTitle(),
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1E1B4B),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),

          // Subtitle
          Text(
            _getSubtitle(),
            style: GoogleFonts.inter(
              fontSize: 16,
              height: 1.6,
              color: const Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildIllustration() {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        color: const Color(0xFFFDF2F8),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Icon(
        _getIcon(),
        size: 80,
        color: const Color(0xFFDB2777),
      ),
    );
  }

  IconData _getIcon() {
    switch (page) {
      case 0:
        return Icons.people_outline_rounded;
      case 1:
        return Icons.inventory_2_outlined;
      case 2:
        return Icons.auto_awesome_outlined;
      default:
        return Icons.help_outline;
    }
  }

  String _getTitle() {
    switch (page) {
      case 0:
        return 'Vos clients, vos mesures';
      case 1:
        return 'Commandes sans stress';
      case 2:
        return 'Stilé IA, votre assistant';
      default:
        return '';
    }
  }

  String _getSubtitle() {
    switch (page) {
      case 0:
        return 'Gardez toutes les mesures et l\'historique de vos clients en un seul endroit.';
      case 1:
        return 'Suivez chaque commande de la création à la livraison, avec alertes automatiques.';
      case 2:
        return 'Créez clients et commandes simplement en parlant. L\'IA fait le reste.';
      default:
        return '';
    }
  }
}
