import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class ControllingPage extends StatefulWidget {
  const ControllingPage({super.key});

  @override
  State<ControllingPage> createState() => _ControllingPageState();
}

class _ControllingPageState extends State<ControllingPage> {
  final DatabaseReference yamRTDB = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
    "https://flutterauthnew-3d200-default-rtdb.asia-southeast1.firebasedatabase.app/",
  ).ref();

  bool autoMode = true;
  bool led1 = false;
  bool led2 = false;
  bool led3 = false;

  // Listen to real‑time changes from Firebase
  void readActuatorStatus() {
    yamRTDB.child('Actuator/autoMode').onValue.listen((event) {
      setState(() {
        autoMode = event.snapshot.value as bool? ?? true;
      });
    });

    yamRTDB.child('Actuator/led1').onValue.listen((event) {
      setState(() {
        led1 = event.snapshot.value as bool? ?? false;
      });
    });

    yamRTDB.child('Actuator/led2').onValue.listen((event) {
      setState(() {
        led2 = event.snapshot.value as bool? ?? false;
      });
    });

    yamRTDB.child('Actuator/led3').onValue.listen((event) {
      setState(() {
        led3 = event.snapshot.value as bool? ?? false;
      });
    });
  }

  // Update functions
  void updateAutoMode(bool value) {
    yamRTDB.child('Actuator/autoMode').set(value);
  }

  void updateLed1(bool value) {
    yamRTDB.child('Actuator/led1').set(value);
  }

  void updateLed2(bool value) {
    yamRTDB.child('Actuator/led2').set(value);
  }

  void updateLed3(bool value) {
    yamRTDB.child('Actuator/led3').set(value);
  }

  @override
  void initState() {
    super.initState();
    readActuatorStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.deepOrange.shade100, Colors.orange.shade50],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom header with back button
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.deepOrange),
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
                        'Control Panel',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                      ),
                    ),
                    const Icon(Icons.toggle_on, color: Colors.deepOrange, size: 32),
                  ],
                ),
              ),
              // Main content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Auto/Manual mode card
                      ModernControlCard(
                        title: 'Control Mode',
                        subtitle: autoMode ? 'AUTO (distance‑based)' : 'MANUAL (manual toggles)',
                        icon: Icons.settings_applications,
                        iconColor: Colors.deepOrange,
                        trailing: Switch(
                          value: autoMode,
                          onChanged: (value) => updateAutoMode(value),
                          activeColor: Colors.deepOrange,
                          activeTrackColor: Colors.deepOrange.shade200,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // LED 1 card
                      ModernControlCard(
                        title: 'RED',
                        subtitle: led1 ? 'ON' : 'OFF',
                        icon: Icons.lightbulb,
                        iconColor: led1 ? Colors.amber : Colors.grey,
                        trailing: Switch(
                          value: led1,
                          onChanged: autoMode ? null : (value) => updateLed1(value),
                          activeColor: Colors.amber,
                          activeTrackColor: Colors.amber.shade200,
                        ),
                        isEnabled: !autoMode,
                      ),
                      // LED 2 card
                      ModernControlCard(
                        title: 'BLUE',
                        subtitle: led2 ? 'ON' : 'OFF',
                        icon: Icons.lightbulb_outline,
                        iconColor: led2 ? Colors.amber : Colors.grey,
                        trailing: Switch(
                          value: led2,
                          onChanged: autoMode ? null : (value) => updateLed2(value),
                          activeColor: Colors.amber,
                          activeTrackColor: Colors.amber.shade200,
                        ),
                        isEnabled: !autoMode,
                      ),
                      // LED 3 card
                      ModernControlCard(
                        title: 'WHITE',
                        subtitle: led3 ? 'ON' : 'OFF',
                        icon: Icons.lightbulb_outline,
                        iconColor: led3 ? Colors.amber : Colors.grey,
                        trailing: Switch(
                          value: led3,
                          onChanged: autoMode ? null : (value) => updateLed3(value),
                          activeColor: Colors.amber,
                          activeTrackColor: Colors.amber.shade200,
                        ),
                        isEnabled: !autoMode,
                      ),
                      if (autoMode)
                        Container(
                          margin: const EdgeInsets.only(top: 24),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.deepOrange, size: 20),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "Automatic mode is active – manual LED controls are disabled.\nSwitch to MANUAL mode to control LEDs individually.",
                                  style: TextStyle(fontSize: 12, color: Colors.black54),
                                ),
                              ),
                            ],
                          ),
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

// Reusable modern control card
class ModernControlCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Widget trailing;
  final bool isEnabled;

  const ModernControlCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.trailing,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shadowColor: Colors.deepOrange.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isEnabled
                ? [Colors.white, Colors.deepOrange.shade50.withOpacity(0.3)]
                : [Colors.grey.shade50, Colors.grey.shade100],
          ),
        ),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isEnabled ? Colors.black87 : Colors.grey.shade600,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isEnabled ? iconColor : Colors.grey.shade500,
            ),
          ),
          trailing: trailing,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
    );
  }
}