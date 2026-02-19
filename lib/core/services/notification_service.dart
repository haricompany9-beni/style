import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';

/// Service de notifications locales
class NotificationService {
  static NotificationService? _instance;
  static NotificationService get instance => _instance ??= NotificationService._();
  
  NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications = 
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Initialise le service de notifications
  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _initialized = true;
    debugPrint('✅ Service de notifications initialisé');
  }

  /// Gère le tap sur une notification
  void _onNotificationTap(NotificationResponse response) {
    debugPrint('Notification tapée: ${response.payload}');
    // TODO: Naviguer vers l'écran approprié selon le payload
  }

  /// Demande la permission (iOS)
  Future<bool> requestPermission() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final result = await _notifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      return result ?? false;
    }
    return true; // Android n'a pas besoin de permission runtime
  }

  /// Affiche une notification simple
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'styliste_pro_channel',
      'StylistePro',
      channelDescription: 'Notifications de l\'application StylistePro',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(id, title, body, details, payload: payload);
  }

  /// Affiche une notification pour une nouvelle commande
  Future<void> notifyNewOrder(String orderNumber, String clientName) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: 'Nouvelle commande',
      body: 'Commande $orderNumber de $clientName',
      payload: 'order:$orderNumber',
    );
  }

  /// Affiche une notification pour une commande prête
  Future<void> notifyOrderReady(String orderNumber, String clientName) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: 'Commande prête !',
      body: 'La commande $orderNumber de $clientName est prête',
      payload: 'order:$orderNumber',
    );
  }

  /// Affiche une notification pour un paiement reçu
  Future<void> notifyPaymentReceived(double amount, String clientName) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: 'Paiement reçu',
      body: '$amount FCFA reçu de $clientName',
      payload: 'payment',
    );
  }

  /// Affiche une notification de rappel de livraison
  Future<void> notifyDeliveryReminder(
    String orderNumber,
    String clientName,
    DateTime deliveryDate,
  ) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: 'Rappel de livraison',
      body: 'Livraison de $orderNumber ($clientName) prévue aujourd\'hui',
      payload: 'order:$orderNumber',
    );
  }

  /// Programme une notification pour plus tard
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'styliste_pro_channel',
      'StylistePro',
      channelDescription: 'Notifications de l\'application StylistePro',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  /// Annule une notification programmée
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Annule toutes les notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Obtient les notifications actives
  Future<List<ActiveNotification>> getActiveNotifications() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final plugin = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await plugin?.getActiveNotifications() ?? [];
    }
    return [];
  }
}
