import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Use the global plugin instance from main.dart
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

class MonitoringPage extends StatefulWidget {
  const MonitoringPage({super.key});

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage> {
  String temperature = '--';
  String humidity = '--';
  String distance = '--';
  String light = '--';

  late DatabaseReference sensorRef;

  // Notification flag to avoid spamming
  bool hasNotifiedForClose = false;
  static const double distanceThreshold = 30.0; // cm

  Future<void> _showDistanceAlert(double distanceCm) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'distance_channel',
      'Distance Alerts',
      channelDescription: 'Alert when object is too close to the sensor',
      importance: Importance.high,
      priority: Priority.high,
    );
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();
    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      0,
      '⚠️ Object Too Close!',
      'Distance: ${distanceCm.toStringAsFixed(1)} cm – please check.',
      platformDetails,
    );
  }

  @override
  void initState() {
    super.initState();
    final database = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL:
      "https://flutterauthnew-3d200-default-rtdb.asia-southeast1.firebasedatabase.app/",
    );
    sensorRef = database.ref().child("Sensor");

    // Temperature listener
    sensorRef.child("temperature").onValue.listen((event) {
      setState(() => temperature = event.snapshot.value?.toString() ?? '--');
    });

    // Humidity listener
    sensorRef.child("humidity").onValue.listen((event) {
      setState(() => humidity = event.snapshot.value?.toString() ?? '--');
    });

    // Distance listener (with notification logic)
    sensorRef.child("distance").onValue.listen((event) {
      final value = event.snapshot.value;
      setState(() => distance = value?.toString() ?? '--');

      // Parse distance as double (supports both int and string)
      double? dist;
      if (value is num) {
        dist = value.toDouble();
      } else if (value is String) {
        dist = double.tryParse(value);
      }

      if (dist != null && dist < distanceThreshold) {
        if (!hasNotifiedForClose) {
          hasNotifiedForClose = true;
          _showDistanceAlert(dist);
        }
      } else {
        // Reset flag when distance is safe again
        hasNotifiedForClose = false;
      }
    });

    // Light listener
    sensorRef.child("light").onValue.listen((event) {
      bool val = event.snapshot.value == true;
      setState(() => light = val ? "BRIGHT" : "DARK");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade100, Colors.lightBlue.shade50],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom header with back button and title
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.blue),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Sensor Dashboard',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                    const Icon(Icons.sensors, color: Colors.blue, size: 32),
                  ],
                ),
              ),
              // Main content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                    children: [
                      DashboardCard(
                        title: 'Temperature',
                        value: '$temperature °C',
                        icon: Icons.thermostat,
                        color: Colors.redAccent,
                      ),
                      DashboardCard(
                        title: 'Humidity',
                        value: '$humidity %',
                        icon: Icons.water_drop,
                        color: Colors.blueAccent,
                      ),
                      DashboardCard(
                        title: 'Distance',
                        value: '$distance cm',
                        icon: Icons.square_foot,
                        color: Colors.greenAccent,
                      ),
                      DashboardCard(
                        title: 'Light',
                        value: light,
                        icon: light == "BRIGHT" ? Icons.light_mode : Icons.nights_stay,
                        color: light == "BRIGHT" ? Colors.orangeAccent : Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Reusable modern dashboard card (unchanged)
class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shadowColor: color.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, color.withOpacity(0.15)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: color),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}