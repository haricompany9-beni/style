import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../core/utils/formatters.dart';

/// Service de notifications locales
class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Initialise le service de notifications
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Initialize timezone
      tz.initializeTimeZones();

      // Android settings
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS settings
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // Initialize
      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Create notification channels for Android
      await _createNotificationChannels();

      _initialized = true;
      debugPrint('NotificationService initialized');
    } catch (e) {
      debugPrint('Error initializing NotificationService: $e');
    }
  }

  /// Crée les channels de notification Android
  Future<void> _createNotificationChannels() async {
    // Channel pour les commandes
    const commandesChannel = AndroidNotificationChannel(
      'commandes',
      'Commandes',
      description: 'Notifications concernant les commandes',
      importance: Importance.high,
      playSound: true,
    );

    // Channel pour les rappels
    const rappelsChannel = AndroidNotificationChannel(
      'rappels',
      'Rappels',
      description: 'Rappels de livraison et paiements',
      importance: Importance.high,
      playSound: true,
    );

    // Create channels
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(commandesChannel);

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(rappelsChannel);
  }

  /// Gestion du tap sur une notification
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // TODO: Navigate based on payload
  }

  /// Programme un rappel de livraison (la veille)
  Future<void> scheduleDeliveryReminder({
    required Map<String, dynamic> commande,
    required Map<String, dynamic> client,
  }) async {
    if (!_initialized) await initialize();

    try {
      final dateLivraison = commande['date_livraison'] as String?;
      if (dateLivraison == null) return;

      final deliveryDate = DateTime.parse(dateLivraison);
      final reminderDate = deliveryDate.subtract(const Duration(days: 1));

      // Don't schedule if in the past
      if (reminderDate.isBefore(DateTime.now())) return;

      final clientName = client['nom'] as String? ?? 'Client';
      final description = commande['description'] as String? ?? 'Commande';

      await _notifications.zonedSchedule(
        commande['id'].hashCode,
        'Livraison demain',
        'La commande de $clientName ($description) doit être livrée demain',
        tz.TZDateTime.from(reminderDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'rappels',
            'Rappels',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'order:${commande['id']}',
      );

      debugPrint('Scheduled delivery reminder for ${commande['id']}');
    } catch (e) {
      debugPrint('Error scheduling delivery reminder: $e');
    }
  }

  /// Affiche une notification de commande prête
  Future<void> showOrderReady({
    required Map<String, dynamic> commande,
    required Map<String, dynamic> client,
  }) async {
    if (!_initialized) await initialize();

    try {
      final clientName = client['nom'] as String? ?? 'Client';
      final description = commande['description'] as String? ?? 'Commande';

      await _notifications.show(
        commande['id'].hashCode,
        'Commande prête ! 🎉',
        'La commande de $clientName ($description) est maintenant prête',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'commandes',
            'Commandes',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: 'order:${commande['id']}',
      );

      debugPrint('Showed order ready notification');
    } catch (e) {
      debugPrint('Error showing order ready notification: $e');
    }
  }

  /// Affiche une notification de paiement reçu
  Future<void> showPaymentReceived({
    required Map<String, dynamic> paiement,
    required Map<String, dynamic> client,
  }) async {
    if (!_initialized) await initialize();

    try {
      final clientName = client['nom'] as String? ?? 'Client';
      final montant = (paiement['montant'] as num?)?.toDouble() ?? 0;

      await _notifications.show(
        paiement['id'].hashCode,
        'Paiement reçu ✅',
        '$clientName a payé ${Formatters.currency(montant)}',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'commandes',
            'Commandes',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: 'payment:${paiement['id']}',
      );

      debugPrint('Showed payment received notification');
    } catch (e) {
      debugPrint('Error showing payment notification: $e');
    }
  }

  /// Programme un rappel personnalisé
  Future<void> scheduleCustomReminder({
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    if (!_initialized) await initialize();

    try {
      // Don't schedule if in the past
      if (scheduledDate.isBefore(DateTime.now())) return;

      await _notifications.zonedSchedule(
        scheduledDate.millisecondsSinceEpoch,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'rappels',
            'Rappels',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );

      debugPrint('Scheduled custom reminder');
    } catch (e) {
      debugPrint('Error scheduling custom reminder: $e');
    }
  }

  /// Annule une notification programmée
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Annule toutes les notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Vérifie les permissions (iOS)
  Future<bool> requestPermissions() async {
    if (!_initialized) await initialize();

    final result = await _notifications
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    return result ?? true;
  }
}
