import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Fonctions helper utilitaires
class Helpers {
  Helpers._();

  /// Affiche un SnackBar
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  /// Affiche un dialog de confirmation
  static Future<bool> showConfirmDialog(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirmer',
    String cancelText = 'Annuler',
    bool isDangerous = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancelText),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: isDangerous
                ? FilledButton.styleFrom(backgroundColor: Colors.red)
                : null,
            child: Text(confirmText),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Affiche un dialog de loading
  static void showLoadingDialog(BuildContext context, {String? message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              if (message != null) ...[
                const SizedBox(height: 16),
                Text(message),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Ferme le dialog de loading
  static void hideLoadingDialog(BuildContext context) {
    Navigator.of(context).pop();
  }

  /// Ouvre un numéro WhatsApp
  static Future<void> openWhatsApp(String phoneNumber, {String? message}) async {
    final phone = phoneNumber.replaceAll(RegExp(r'\D'), '');
    final text = message != null ? Uri.encodeComponent(message) : '';
    final url = 'https://wa.me/$phone?text=$text';
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  /// Ouvre l'application de téléphone
  static Future<void> makePhoneCall(String phoneNumber) async {
    final url = 'tel:$phoneNumber';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  /// Ouvre l'application email
  static Future<void> sendEmail(String email, {String? subject, String? body}) async {
    final subjectEncoded = subject != null ? Uri.encodeComponent(subject) : '';
    final bodyEncoded = body != null ? Uri.encodeComponent(body) : '';
    final url = 'mailto:$email?subject=$subjectEncoded&body=$bodyEncoded';
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  /// Vérifie si un fichier existe
  static Future<bool> fileExists(String path) async {
    return File(path).exists();
  }

  /// Obtient la taille d'un fichier
  static Future<int> getFileSize(String path) async {
    final file = File(path);
    if (await file.exists()) {
      return file.length();
    }
    return 0;
  }

  /// Génère une couleur depuis un texte (pour avatars)
  static Color colorFromString(String text) {
    var hash = 0;
    for (var i = 0; i < text.length; i++) {
      hash = text.codeUnitAt(i) + ((hash << 5) - hash);
    }
    
    final hue = (hash % 360).toDouble();
    return HSLColor.fromAHSL(1.0, hue, 0.6, 0.5).toColor();
  }

  /// Génère un ID unique simple
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Vérifie si une date est passée
  static bool isDatePassed(DateTime date) {
    return date.isBefore(DateTime.now());
  }

  /// Vérifie si une date est aujourd'hui
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && 
           date.month == now.month && 
           date.day == now.day;
  }

  /// Vérifie si une date est dans le futur
  static bool isFuture(DateTime date) {
    return date.isAfter(DateTime.now());
  }

  /// Calcule le nombre de jours jusqu'à une date
  static int daysUntil(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(DateTime(now.year, now.month, now.day));
    return difference.inDays;
  }

  /// Calcule le pourcentage de paiement
  static double calculatePaymentProgress(double paid, double total) {
    if (total == 0) return 0;
    return (paid / total * 100).clamp(0, 100);
  }

  /// Vérifie si le paiement est complet
  static bool isFullyPaid(double paid, double total) {
    return paid >= total && total > 0;
  }

  /// Calcule le reste à payer
  static double calculateRemaining(double paid, double total) {
    return (total - paid).clamp(0, double.infinity);
  }

  /// Debug print conditionnel
  static void debugLog(String message, {String? tag}) {
    if (const bool.fromEnvironment('dart.vm.product')) return;
    final prefix = tag != null ? '[$tag] ' : '';
    debugPrint('$prefix$message');
  }

  /// Attend un délai
  static Future<void> delay(Duration duration) {
    return Future.delayed(duration);
  }
}
