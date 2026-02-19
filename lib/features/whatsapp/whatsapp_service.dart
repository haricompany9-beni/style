import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/utils/formatters.dart';

/// Service d'automatisation WhatsApp
class WhatsAppService {
  static final WhatsAppService instance = WhatsAppService._();
  WhatsAppService._();

  /// Envoie une confirmation de commande
  Future<bool> sendOrderConfirmation({
    required Map<String, dynamic> commande,
    required Map<String, dynamic> client,
    required String atelierName,
  }) async {
    final clientName = client['nom'] as String? ?? 'Client';
    final telephone = client['telephone'] as String?;
    
    if (telephone == null || telephone.isEmpty) {
      debugPrint('No phone number for client');
      return false;
    }

    final description = commande['description'] as String? ?? 'Commande';
    final dateLivraison = commande['date_livraison'] != null
        ? Formatters.date(DateTime.parse(commande['date_livraison'] as String))
        : 'À définir';
    final prixTotal = (commande['prix_total'] as num?)?.toDouble() ?? 0;
    final montantPaye = (commande['montant_paye'] as num?)?.toDouble() ?? 0;
    final reste = prixTotal - montantPaye;

    final message = '''
Bonjour $clientName ! 👗
Votre commande a bien été enregistrée.

✅ *$description*
📅 Livraison prévue: $dateLivraison
💰 Prix: ${Formatters.currency(prixTotal)}
💳 Acompte reçu: ${Formatters.currency(montantPaye)}

Reste à payer: *${Formatters.currency(reste)}*

Merci de votre confiance ! — $atelierName
''';

    return await _sendMessage(telephone, message);
  }

  /// Envoie une notification de tenue prête
  Future<bool> sendReadyNotification({
    required Map<String, dynamic> commande,
    required Map<String, dynamic> client,
    required String atelierName,
    List<String>? mobileMoneyNumbers,
  }) async {
    final clientName = client['nom'] as String? ?? 'Client';
    final telephone = client['telephone'] as String?;
    
    if (telephone == null || telephone.isEmpty) {
      debugPrint('No phone number for client');
      return false;
    }

    final description = commande['description'] as String? ?? 'Votre tenue';
    final prixTotal = (commande['prix_total'] as num?)?.toDouble() ?? 0;
    final montantPaye = (commande['montant_paye'] as num?)?.toDouble() ?? 0;
    final reste = prixTotal - montantPaye;

    String paymentInfo = '';
    if (mobileMoneyNumbers != null && mobileMoneyNumbers.isNotEmpty) {
      paymentInfo = '\n\nPayement: ${mobileMoneyNumbers.join(', ')}';
    }

    final message = '''
🎉 Bonne nouvelle $clientName !
Votre tenue est *PRÊTE* !

👗 $description
💰 Reste à payer: *${Formatters.currency(reste)}*$paymentInfo

Nous vous attendons ! — $atelierName
''';

    return await _sendMessage(telephone, message);
  }

  /// Envoie un reçu de paiement
  Future<bool> sendPaymentReceipt({
    required Map<String, dynamic> paiement,
    required Map<String, dynamic> commande,
    required Map<String, dynamic> client,
    required String atelierName,
  }) async {
    final clientName = client['nom'] as String? ?? 'Client';
    final telephone = client['telephone'] as String?;
    
    if (telephone == null || telephone.isEmpty) {
      debugPrint('No phone number for client');
      return false;
    }

    final montant = (paiement['montant'] as num?)?.toDouble() ?? 0;
    final datePaiement = paiement['created_at'] != null
        ? Formatters.date(DateTime.parse(paiement['created_at'] as String), format: 'dd/MM/yyyy HH:mm')
        : 'Aujourd\'hui';
    
    final prixTotal = (commande['prix_total'] as num?)?.toDouble() ?? 0;
    final montantPaye = (commande['montant_paye'] as num?)?.toDouble() ?? 0;
    final reste = prixTotal - montantPaye;

    final message = '''
✅ Reçu de paiement

Client: $clientName
Montant reçu: *${Formatters.currency(montant)}*
Date: $datePaiement

Total commande: ${Formatters.currency(prixTotal)}
Total payé: ${Formatters.currency(montantPaye)}
Reste: *${Formatters.currency(reste)}*

Merci ! — $atelierName
''';

    return await _sendMessage(telephone, message);
  }

  /// Envoie un rappel de paiement
  Future<bool> sendPaymentReminder({
    required Map<String, dynamic> commande,
    required Map<String, dynamic> client,
    required String atelierName,
  }) async {
    final clientName = client['nom'] as String? ?? 'Client';
    final telephone = client['telephone'] as String?;
    
    if (telephone == null || telephone.isEmpty) {
      debugPrint('No phone number for client');
      return false;
    }

    final prixTotal = (commande['prix_total'] as num?)?.toDouble() ?? 0;
    final montantPaye = (commande['montant_paye'] as num?)?.toDouble() ?? 0;
    final reste = prixTotal - montantPaye;

    if (reste <= 0) {
      debugPrint('No remaining balance');
      return false;
    }

    final message = '''
Bonjour $clientName,

Petit rappel amical concernant votre commande.

Reste à payer: *${Formatters.currency(reste)}*

N'hésitez pas à nous contacter pour plus d'informations.

— $atelierName
''';

    return await _sendMessage(telephone, message);
  }

  /// Envoie un message personnalisé
  Future<bool> sendCustomMessage({
    required String telephone,
    required String message,
  }) async {
    return await _sendMessage(telephone, message);
  }

  /// Envoie un message via WhatsApp (méthode privée)
  Future<bool> _sendMessage(String phoneNumber, String message) async {
    try {
      // Clean phone number (remove spaces, dashes, etc.)
      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      
      // Encode message for URL
      final encodedMessage = Uri.encodeComponent(message);
      
      // Create WhatsApp URL
      final url = Uri.parse('https://wa.me/$cleanNumber?text=$encodedMessage');
      
      // Launch WhatsApp
      final canLaunch = await canLaunchUrl(url);
      if (canLaunch) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
        return true;
      } else {
        debugPrint('Cannot launch WhatsApp URL');
        return false;
      }
    } catch (e) {
      debugPrint('Error sending WhatsApp message: $e');
      return false;
    }
  }

  /// Ouvre WhatsApp pour un contact (sans message pré-rempli)
  Future<bool> openWhatsAppChat(String phoneNumber) async {
    try {
      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      final url = Uri.parse('https://wa.me/$cleanNumber');
      
      final canLaunch = await canLaunchUrl(url);
      if (canLaunch) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error opening WhatsApp: $e');
      return false;
    }
  }

  /// Vérifie si WhatsApp est installé (approximatif)
  Future<bool> isWhatsAppInstalled() async {
    try {
      final url = Uri.parse('https://wa.me/');
      return await canLaunchUrl(url);
    } catch (e) {
      return false;
    }
  }
}
