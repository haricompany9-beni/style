import 'package:intl/intl.dart';

/// Formatters pour affichage de données
class Formatters {
  Formatters._();

  /// Formate un montant en FCFA
  static String currency(double amount, {String symbol = 'FCFA'}) {
    final formatter = NumberFormat('#,##0', 'fr_FR');
    return '${formatter.format(amount)} $symbol';
  }

  /// Formate un numéro de téléphone
  static String telephone(String phone) {
    // Enlever tous les caractères non numériques
    final cleaned = phone.replaceAll(RegExp(r'\D'), '');
    
    if (cleaned.length >= 8) {
      // Format: XX XX XX XX
      final parts = <String>[];
      for (var i = 0; i < cleaned.length; i += 2) {
        final end = i + 2;
        parts.add(cleaned.substring(i, end > cleaned.length ? cleaned.length : end));
      }
      return parts.join(' ');
    }
    return phone;
  }

  /// Formate une date
  static String date(DateTime date, {String format = 'dd/MM/yyyy'}) {
    return DateFormat(format, 'fr_FR').format(date);
  }

  /// Formate une date avec heure
  static String dateTime(DateTime date, {String format = 'dd/MM/yyyy à HH:mm'}) {
    return DateFormat(format, 'fr_FR').format(date);
  }

  /// Formate une date relative (il y a X jours)
  static String dateRelative(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'À l\'instant';
        }
        return 'Il y a ${difference.inMinutes} min';
      }
      return 'Il y a ${difference.inHours}h';
    } else if (difference.inDays == 1) {
      return 'Hier';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays} jours';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return 'Il y a $weeks semaine${weeks > 1 ? 's' : ''}';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return 'Il y a $months mois';
    } else {
      final years = (difference.inDays / 365).floor();
      return 'Il y a $years an${years > 1 ? 's' : ''}';
    }
  }

  /// Formate un numéro de commande (CMD-YYYYMMDD-XXX)
  static String numeroCommande(int id, DateTime date) {
    final dateStr = DateFormat('yyyyMMdd').format(date);
    final idStr = id.toString().padLeft(3, '0');
    return 'CMD-$dateStr-$idStr';
  }

  /// Formate une initiale pour avatar (ex: Jean Dupont -> JD)
  static String initials(String name) {
    if (name.isEmpty) return '?';
    
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0].substring(0, 1).toUpperCase();
    }
    return '${parts[0].substring(0, 1)}${parts[1].substring(0, 1)}'.toUpperCase();
  }

  /// Formate un statut de commande
  static String statut(String statut) {
    switch (statut) {
      case 'en_attente':
        return 'En attente';
      case 'en_cours':
        return 'En cours';
      case 'pret':
        return 'Prêt';
      case 'livre':
        return 'Livré';
      default:
        return statut;
    }
  }

  /// Formate une méthode de paiement
  static String methodePaiement(String methode) {
    switch (methode) {
      case 'cash':
        return 'Espèces';
      case 'mtn':
        return 'MTN Mobile Money';
      case 'orange':
        return 'Orange Money';
      case 'wave':
        return 'Wave';
      case 'bancaire':
        return 'Virement bancaire';
      default:
        return methode;
    }
  }

  /// Formate un pourcentage
  static String percentage(double value, {int decimals = 0}) {
    return '${value.toStringAsFixed(decimals)}%';
  }

  /// Formate une taille de fichier
  static String fileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// Capitalise la première lettre
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return '${text[0].toUpperCase()}${text.substring(1).toLowerCase()}';
  }

  /// Tronque un texte avec ellipsis
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
}
