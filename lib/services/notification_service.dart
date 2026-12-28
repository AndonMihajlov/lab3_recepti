import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

// Нотификации:
// - Firebase Cloud Messaging (push) – пораки испратени од Firebase конзолата;
// - локален дневен потсетник за рандом рецепт на денот, во време по избор.
// Со клик на нотификацијата се отвора рандом рецепт.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int _dailyReminderId = 0;
  static const int _instantId = 1;
  static const String _hourKey = 'reminder_hour';
  static const String _minuteKey = 'reminder_minute';
  static const TimeOfDay defaultTime = TimeOfDay(hour: 10, minute: 0);

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'daily_recipe',
    'Рецепт на денот',
    description: 'Дневен потсетник за рандом рецепт на денот',
    importance: Importance.high,
  );

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  GlobalKey<NavigatorState>? _navigatorKey;
  bool _initialized = false;

  // FCM токенот на уредот. Се користи за тест push порака од Firebase конзолата.
  String? fcmToken;

  NotificationDetails get _details => NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      );

  Future<void> init(GlobalKey<NavigatorState> navigatorKey) async {
    if (_initialized) return;
    _initialized = true;
    _navigatorKey = navigatorKey;

    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Skopje'));

    await _local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (_) => _openRandomRecipe(),
    );

    final android = _local.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(_channel);
    await android?.requestNotificationsPermission();

    await _initFirebaseMessaging();

    await scheduleDailyReminder(await getReminderTime());

    // Ако апликацијата била исклучена и е отворена преку локална нотификација.
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _openRandomRecipe();
    }
  }

  Future<void> _initFirebaseMessaging() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();

      fcmToken = await messaging.getToken();
      debugPrint('FCM token: $fcmToken');
      await messaging.subscribeToTopic('daily_recipe');

      // Кога апликацијата е отворена, Android не ја прикажува push пораката сам,
      // па ја прикажуваме како локална нотификација.
      FirebaseMessaging.onMessage.listen((message) {
        final notification = message.notification;
        if (notification != null) {
          showNow(
            title: notification.title ?? 'Рецепт на денот',
            body: notification.body ?? '',
          );
        }
      });

      // Клик на push порака додека апликацијата е во позадина.
      FirebaseMessaging.onMessageOpenedApp.listen((_) => _openRandomRecipe());

      // Клик на push порака додека апликацијата била исклучена.
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _openRandomRecipe();
      }
    } catch (e) {
      debugPrint('Firebase Messaging грешка: $e');
    }
  }

  Future<TimeOfDay> getReminderTime() async {
    final prefs = await SharedPreferences.getInstance();
    return TimeOfDay(
      hour: prefs.getInt(_hourKey) ?? defaultTime.hour,
      minute: prefs.getInt(_minuteKey) ?? defaultTime.minute,
    );
  }

  // Закажува нотификација секој ден во избраното време.
  Future<void> scheduleDailyReminder(TimeOfDay time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_hourKey, time.hour);
    await prefs.setInt(_minuteKey, time.minute);

    await _local.cancel(_dailyReminderId);

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _local.zonedSchedule(
      _dailyReminderId,
      'Рецепт на денот 🍽️',
      'Отвори ја апликацијата и види кој рецепт те чека денес!',
      scheduled,
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'random',
    );
  }

  Future<void> showNow({required String title, required String body}) {
    return _local.show(_instantId, title, body, _details, payload: 'random');
  }

  // Го отвора деталниот екран без id, што значи рандом рецепт.
  void _openRandomRecipe([int attempt = 0]) {
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      // Апликацијата уште се стартува, пробуваме повторно наскоро.
      if (attempt < 10) {
        Future.delayed(
          const Duration(milliseconds: 300),
          () => _openRandomRecipe(attempt + 1),
        );
      }
      return;
    }
    navigator.pushNamed('/details');
  }
}
