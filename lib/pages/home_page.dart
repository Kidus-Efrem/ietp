import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'controls_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic> data = {};
  Timer? timer;

  @override
  void initState() {
    super.initState();
    fetchData(); // fetch immediately
    timer = Timer.periodic(const Duration(seconds: 2), (_) => fetchData());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> fetchData() async {
    try {
      final response = await http.get(Uri.parse('http://192.168.4.1/data'));
      if (response.statusCode == 200) {
        setState(() {
          data = jsonDecode(response.body);
        });
      }
    } catch (e) {
      // Handle network errors silently
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hydroponics Monitor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ControlsPage()),
              );
            },
          )
        ],
      ),
      body: data.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  sensorCard('Water', data['water'] ?? '---'),
                  sensorCard('Moisture', '${data['moisture_status'] ?? '---'} (${data['moisture_value'] ?? 0})'),
                  sensorCard('Temperature', '${data['temp'] ?? 0} °C'),
                  sensorCard('Humidity', '${data['hum'] ?? 0} %'),
                  sensorCard('Pump', '${data['pump'] ?? 'OFF'} (${data['pump_mode'] ?? 'AUTO'})'),
                  sensorCard('Fan', '${data['fan'] ?? 'OFF'} (${data['fan_mode'] ?? 'AUTO'})'),
                ],
              ),
            ),
    );
  }

  Widget sensorCard(String title, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(title),
        trailing: Text(value),
      ),
    );
  }
}
