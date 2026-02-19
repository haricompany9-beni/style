import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Gestionnaire d'erreurs global
class GlobalErrorHandler {
  static void handleError(dynamic error, {VoidCallback? onRetry}) {
    debugPrint('Global error: $error');
    
    // Get error message
    final message = _getErrorMessage(error);
    
    // Show error snackbar (needs context, will be called from widgets)
    // For now, just log it
    debugPrint('Error message: $message');
  }

  static String _getErrorMessage(dynamic error) {
    final errorStr = error.toString().toLowerCase();

    if (errorStr.contains('network') || errorStr.contains('connexion') || errorStr.contains('socket')) {
      return 'Vérifiez votre connexion internet';
    } else if (errorStr.contains('auth') || errorStr.contains('unauthorized')) {
      return 'Session expirée, veuillez vous reconnecter';
    } else if (errorStr.contains('404') || errorStr.contains('not found')) {
      return 'Données introuvables';
    } else if (errorStr.contains('500') || errorStr.contains('server')) {
      return 'Erreur serveur, réessayez plus tard';
    } else if (errorStr.contains('timeout')) {
      return 'Délai d\'attente dépassé';
    }

    return 'Une erreur est survenue';
  }

  /// Affiche un SnackBar d'erreur stylé
  static void showErrorSnackBar(
    BuildContext context,
    String message, {
    VoidCallback? onRetry,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.inter(
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF1E1B4B),
        behavior: SnackBarBehavior.floating,
        action: onRetry != null
            ? SnackBarAction(
                label: 'Réessayer',
                textColor: const Color(0xFFDB2777),
                onPressed: onRetry,
              )
            : null,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// Affiche un SnackBar de succès
  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF10B981)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.inter(),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Affiche un SnackBar d'info
  static void showInfoSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info, color: Color(0xFF3B82F6)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.inter(),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
