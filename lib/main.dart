import 'package:flutter/material.dart';
import 'package:flutter_auth_neww/controling.dart';
import 'package:flutter_auth_neww/home.dart';
import 'package:flutter_auth_neww/login.dart';
import 'package:flutter_auth_neww/monitoring.dart';
import 'package:flutter_auth_neww/register.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'firebase_options.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

Future<void> initializeNotifications() async {
  final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
  flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>();

  // 1. Create the notification channel (Android 8.0+)
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'distance_channel',
    'Distance Alerts',
    description: 'Alert when object is too close to the sensor',
    importance: Importance.high,
  );
  await androidPlugin?.createNotificationChannel(channel);
  print('✅ Notification channel created');

  // 2. Request permission (Android 13+)
  // Correct method name: requestNotificationsPermission
  final bool? granted = await androidPlugin?.requestNotificationsPermission();
  print('🔔 Notification permission granted: $granted');

  // 3. Initialize the plugin
  const AndroidInitializationSettings androidSettings =
  AndroidInitializationSettings('@mipmap/ic_launcher');
  const DarwinInitializationSettings iosSettings =
  DarwinInitializationSettings();
  const InitializationSettings settings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );
  await flutterLocalNotificationsPlugin.initialize(settings);
  print('✅ Notifications fully initialized');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeNotifications();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      initialRoute: '/',
      routes: {
        '/': (context) => const RegisterPage(),
        '/LoginPage': (context) => const LoginPage(),
        '/HomePage': (context) => const HomePage(),
        '/MonitoringPage': (context) => const MonitoringPage(),
        '/ControllingPage': (context) => const ControllingPage(),
      },
    );
  }
}