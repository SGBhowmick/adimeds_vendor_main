import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isAlarmEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isAlarmEnabled = prefs.getBool('enable_order_alarm') ?? true;
    });
  }

  Future<void> _toggleAlarm(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('enable_order_alarm', value);
    setState(() {
      _isAlarmEnabled = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text("New Order Alarm"),
            subtitle: const Text(
              "Play loud sound and show popup when app is open",
            ),
            secondary: const Icon(Icons.alarm, color: Colors.green),
            value: _isAlarmEnabled,
            onChanged: _toggleAlarm,
            activeColor: Colors.green,
          ),
        ],
      ),
    );
  }
}
