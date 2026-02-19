import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

/// Type d'intention détectée
enum StileIntent {
  createClient,
  createOrder,
  addPayment,
  updateMeasures,
  queryOrder,
  unknown,
}

/// Résultat de l'analyse
class StileResult {
  final StileIntent intent;
  final Map<String, dynamic> data;
  final String message;
  final bool needsConfirmation;

  StileResult({
    required this.intent,
    required this.data,
    required this.message,
    this.needsConfirmation = false,
  });
}

/// Service d'assistant vocal Stilé IA
class StileIaService {
  static final StileIaService instance = StileIaService._();
  StileIaService._();

  final stt.SpeechToText _speech = stt.SpeechToText();
  final AudioRecorder _recorder = AudioRecorder();
  
  bool _isInitialized = false;
  bool _isListening = false;
  String _currentTranscript = '';

  final StreamController<double> _amplitudeController = StreamController<double>.broadcast();
  Stream<double> get amplitudeStream => _amplitudeController.stream;

  bool get isListening => _isListening;
  String get currentTranscript => _currentTranscript;

  /// Initialise le service
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      _isInitialized = await _speech.initialize(
        onError: (error) => debugPrint('Speech error: $error'),
        onStatus: (status) => debugPrint('Speech status: $status'),
      );
      return _isInitialized;
    } catch (e) {
      debugPrint('Error initializing speech: $e');
      return false;
    }
  }

  /// Démarre l'écoute
  Future<bool> startListening() async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) return false;
    }

    try {
      // Start recording for audio visualization
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: '${(await getTemporaryDirectory()).path}/temp_audio.m4a',
      );

      // Start speech recognition
      await _speech.listen(
        onResult: (result) {
          _currentTranscript = result.recognizedWords;
        },
        localeId: 'fr_FR',
        listenMode: stt.ListenMode.confirmation,
      );

      _isListening = true;

      // Simulate amplitude for visualization
      _startAmplitudeSimulation();

      return true;
    } catch (e) {
      debugPrint('Error starting listening: $e');
      return false;
    }
  }

  /// Arrête l'écoute
  Future<String> stopListening() async {
    try {
      await _recorder.stop();
      await _speech.stop();
      _isListening = false;
      _stopAmplitudeSimulation();
      return _currentTranscript;
    } catch (e) {
      debugPrint('Error stopping listening: $e');
      return '';
    }
  }

  /// Analyse l'intention et extrait les données
  Future<StileResult> analyze(String transcript) async {
    final lowerTranscript = transcript.toLowerCase();

    // Détection de l'intention
    if (_matchesPattern(lowerTranscript, ['nouveau client', 'créer client', 'ajouter client'])) {
      return _handleCreateClient(transcript);
    } else if (_matchesPattern(lowerTranscript, ['nouvelle commande', 'créer commande', 'ajouter commande'])) {
      return _handleCreateOrder(transcript);
    } else if (_matchesPattern(lowerTranscript, ['encaisser', 'paiement', 'verser', 'payer'])) {
      return _handleAddPayment(transcript);
    } else if (_matchesPattern(lowerTranscript, ['mesure', 'taille', 'dimension'])) {
      return _handleUpdateMeasures(transcript);
    } else if (_matchesPattern(lowerTranscript, ['statut', 'état', 'où en est', 'commande de'])) {
      return _handleQueryOrder(transcript);
    }

    return StileResult(
      intent: StileIntent.unknown,
      data: {},
      message: "Je n'ai pas bien compris. Pouvez-vous répéter ?",
    );
  }

  /// Création de client
  StileResult _handleCreateClient(String transcript) {
    final data = <String, dynamic>{};

    // Extraire le nom (après "nouveau client", "créer client", etc.)
    final nameMatch = RegExp(r'(?:nouveau|créer|ajouter)\s+client\s+([A-Z][a-zéèêàâôûïü]+(?:\s+[A-Z][a-zéèêàâôûïü]+)?)', caseSensitive: false)
        .firstMatch(transcript);
    if (nameMatch != null) {
      data['nom'] = nameMatch.group(1);
    }

    // Extraire le téléphone
    final phoneMatch = RegExp(r'(?:téléphone|tel|numéro)\s*(?::)?\s*(\+?[0-9\s]{8,15})')
        .firstMatch(transcript);
    if (phoneMatch != null) {
      data['telephone'] = phoneMatch.group(1)?.replaceAll(' ', '');
    }

    if (data.isEmpty) {
      return StileResult(
        intent: StileIntent.unknown,
        data: {},
        message: "Je n'ai pas compris le nom du client. Pouvez-vous répéter ?",
      );
    }

    return StileResult(
      intent: StileIntent.createClient,
      data: data,
      message: "J'ai compris. Vous voulez créer un client ${data['nom']}${data['telephone'] != null ? ' avec le numéro ${data['telephone']}' : ''} ?",
      needsConfirmation: true,
    );
  }

  /// Création de commande
  StileResult _handleCreateOrder(String transcript) {
    final data = <String, dynamic>{};

    // Extraire le nom du client
    final clientMatch = RegExp(r'(?:pour|client)\s+([A-Z][a-zéèêàâôûïü]+(?:\s+[A-Z][a-zéèêàâôûïü]+)?)', caseSensitive: false)
        .firstMatch(transcript);
    if (clientMatch != null) {
      data['client_nom'] = clientMatch.group(1);
    }

    // Extraire la date de livraison
    if (transcript.contains('demain')) {
      data['date_livraison'] = DateTime.now().add(const Duration(days: 1));
    } else {
      final daysMatch = RegExp(r'dans\s+(\d+)\s+jours?').firstMatch(transcript);
      if (daysMatch != null) {
        final days = int.tryParse(daysMatch.group(1) ?? '0') ?? 0;
        data['date_livraison'] = DateTime.now().add(Duration(days: days));
      }
    }

    // Extraire le prix
    final priceMatch = RegExp(r'(\d+(?:\s?\d{3})*)\s*(?:fcfa|francs?|f\b)', caseSensitive: false)
        .firstMatch(transcript);
    if (priceMatch != null) {
      data['prix'] = double.tryParse(priceMatch.group(1)?.replaceAll(' ', '') ?? '0');
    }

    if (data.isEmpty) {
      return StileResult(
        intent: StileIntent.unknown,
        data: {},
        message: "Je n'ai pas compris les détails de la commande. Pouvez-vous répéter ?",
      );
    }

    String message = "J'ai compris. Vous voulez créer une commande";
    if (data['client_nom'] != null) message += " pour ${data['client_nom']}";
    if (data['date_livraison'] != null) message += " avec livraison le ${_formatDate(data['date_livraison'])}";
    if (data['prix'] != null) message += " à ${data['prix']} FCFA";
    message += " ?";

    return StileResult(
      intent: StileIntent.createOrder,
      data: data,
      message: message,
      needsConfirmation: true,
    );
  }

  /// Ajout de paiement
  StileResult _handleAddPayment(String transcript) {
    final data = <String, dynamic>{};

    // Extraire le montant
    final amountMatch = RegExp(r'(\d+(?:\s?\d{3})*)\s*(?:fcfa|francs?|f\b)', caseSensitive: false)
        .firstMatch(transcript);
    if (amountMatch != null) {
      data['montant'] = double.tryParse(amountMatch.group(1)?.replaceAll(' ', '') ?? '0');
    }

    // Extraire le client/commande
    final clientMatch = RegExp(r'(?:pour|de|client)\s+([A-Z][a-zéèêàâôûïü]+(?:\s+[A-Z][a-zéèêàâôûïü]+)?)', caseSensitive: false)
        .firstMatch(transcript);
    if (clientMatch != null) {
      data['client_nom'] = clientMatch.group(1);
    }

    // Extraire la méthode de paiement
    if (transcript.toLowerCase().contains('mtn') || transcript.toLowerCase().contains('momo')) {
      data['methode'] = 'mtn';
    } else if (transcript.toLowerCase().contains('orange')) {
      data['methode'] = 'orange';
    } else if (transcript.toLowerCase().contains('wave')) {
      data['methode'] = 'wave';
    } else {
      data['methode'] = 'cash';
    }

    if (data['montant'] == null) {
      return StileResult(
        intent: StileIntent.unknown,
        data: {},
        message: "Je n'ai pas compris le montant. Pouvez-vous répéter ?",
      );
    }

    return StileResult(
      intent: StileIntent.addPayment,
      data: data,
      message: "J'ai compris. Vous voulez encaisser ${data['montant']} FCFA${data['client_nom'] != null ? ' pour ${data['client_nom']}' : ''} par ${_formatMethode(data['methode'])} ?",
      needsConfirmation: true,
    );
  }

  /// Mise à jour des mesures
  StileResult _handleUpdateMeasures(String transcript) {
    final data = <String, dynamic>{};

    // Extraire le client
    final clientMatch = RegExp(r'(?:de|pour|client)\s+([A-Z][a-zéèêàâôûïü]+(?:\s+[A-Z][a-zéèêàâôûïü]+)?)', caseSensitive: false)
        .firstMatch(transcript);
    if (clientMatch != null) {
      data['client_nom'] = clientMatch.group(1);
    }

    // Extraire les mesures
    final measures = <String, double>{};
    
    final patterns = {
      'epaule': r'épaule\s+(\d+)',
      'poitrine': r'poitrine\s+(\d+)',
      'taille': r'taille\s+(\d+)',
      'hanche': r'hanche\s+(\d+)',
      'longueur': r'longueur\s+(\d+)',
    };

    for (final entry in patterns.entries) {
      final match = RegExp(entry.value, caseSensitive: false).firstMatch(transcript);
      if (match != null) {
        measures[entry.key] = double.tryParse(match.group(1) ?? '0') ?? 0;
      }
    }

    data['mesures'] = measures;

    if (measures.isEmpty) {
      return StileResult(
        intent: StileIntent.unknown,
        data: {},
        message: "Je n'ai pas compris les mesures. Pouvez-vous répéter ?",
      );
    }

    return StileResult(
      intent: StileIntent.updateMeasures,
      data: data,
      message: "J'ai compris. Vous voulez enregistrer les mesures${data['client_nom'] != null ? ' de ${data['client_nom']}' : ''} ?",
      needsConfirmation: true,
    );
  }

  /// Requête sur une commande
  StileResult _handleQueryOrder(String transcript) {
    final data = <String, dynamic>{};

    // Extraire le client
    final clientMatch = RegExp(r'(?:de|pour|client)\s+([A-Z][a-zéèêàâôûïü]+(?:\s+[A-Z][a-zéèêàâôûïü]+)?)', caseSensitive: false)
        .firstMatch(transcript);
    if (clientMatch != null) {
      data['client_nom'] = clientMatch.group(1);
    }

    if (data.isEmpty) {
      return StileResult(
        intent: StileIntent.unknown,
        data: {},
        message: "Je n'ai pas compris le nom du client. Pouvez-vous répéter ?",
      );
    }

    return StileResult(
      intent: StileIntent.queryOrder,
      data: data,
      message: "Je recherche la commande de ${data['client_nom']}...",
    );
  }

  /// Vérifie si le texte correspond à un pattern
  bool _matchesPattern(String text, List<String> patterns) {
    return patterns.any((pattern) => text.contains(pattern));
  }

  /// Formate une date
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Formate une méthode de paiement
  String _formatMethode(String methode) {
    switch (methode) {
      case 'mtn':
        return 'MTN MoMo';
      case 'orange':
        return 'Orange Money';
      case 'wave':
        return 'Wave';
      case 'cash':
        return 'espèces';
      default:
        return methode;
    }
  }

  /// Démarre la simulation d'amplitude
  Timer? _amplitudeTimer;
  void _startAmplitudeSimulation() {
    _amplitudeTimer?.cancel();
    _amplitudeTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      // Simulate amplitude between 0.2 and 1.0
      final amplitude = 0.2 + (0.8 * (DateTime.now().millisecondsSinceEpoch % 1000) / 1000);
      _amplitudeController.add(amplitude);
    });
  }

  /// Arrête la simulation d'amplitude
  void _stopAmplitudeSimulation() {
    _amplitudeTimer?.cancel();
    _amplitudeController.add(0.0);
  }

  /// Libère les ressources
  void dispose() {
    _amplitudeController.close();
    _recorder.dispose();
  }
}
