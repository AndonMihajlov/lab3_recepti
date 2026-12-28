import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/details.dart';
import 'screens/favorites.dart';
import 'screens/home.dart';
import 'screens/meals.dart';
import 'screens/reminder.dart';
import 'services/favorites_service.dart';
import 'services/notification_service.dart';

// Потребен е за отворање екран од нотификација, надвор од некој widget.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Се повикува кога ќе пристигне push порака, а апликацијата е во позадина.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await FavoritesService.instance.load();

  runApp(const MyApp());

  NotificationService.instance.init(navigatorKey);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Рецепти',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/meals': (context) => const MealsScreen(),
        '/details': (context) => const MealDetailsScreen(),
        '/favorites': (context) => const FavoritesScreen(),
        '/reminder': (context) => const ReminderScreen(),
      },
    );
  }
}
