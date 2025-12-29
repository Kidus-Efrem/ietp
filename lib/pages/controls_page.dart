import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dashboard_page.dart';
import 'connection_page.dart';
import '../services/esp32_service.dart';

class ControlsPage extends StatefulWidget {
  const ControlsPage({super.key});

  @override
  State<ControlsPage> createState() => _ControlsPageState();
}

class _ControlsPageState extends State<ControlsPage> {
  late final Esp32Service esp32Service;
  late bool localAutoMode;
  late bool localPumpOn;
  late bool localFanOn;

  @override
  void initState() {
    super.initState();
    esp32Service = context.read<Esp32Service>();
    localAutoMode = esp32Service.autoMode;
    localPumpOn = esp32Service.pumpOn;
    localFanOn = esp32Service.fanOn;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sync locals with service when service updates
    localAutoMode = esp32Service.autoMode;
    localPumpOn = esp32Service.pumpOn;
    localFanOn = esp32Service.fanOn;
  }

  @override
  Widget build(BuildContext context) {
    // esp32Service is already set

    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.green,
        title: const Text("Control Settings"),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Chip(
              avatar: Icon(
                esp32Service.wifiConnected ? Icons.wifi : Icons.wifi_off,
                size: 16,
                color: esp32Service.wifiConnected ? Colors.green : Colors.grey,
              ),
              label: Text(esp32Service.wifiConnected ? "Connected" : "Disconnected"),
            ),
          )
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          systemStatusCard(),
          const SizedBox(height: 16),
          deviceControlCard(),
          const SizedBox(height: 16),
          wifiConnectionCard(),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const DashboardPage()),
            );
          }
          if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ConnectionPage()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard), label: "Dashboard"),
          BottomNavigationBarItem(
              icon: Icon(Icons.tune), label: "Control"),
          BottomNavigationBarItem(icon: Icon(Icons.wifi), label: "Connection"),
        ],
      ),
    );
  }

  // ================= SYSTEM STATUS =================

  Widget systemStatusCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: const [
            Icon(Icons.bolt, color: Colors.green),
            SizedBox(width: 8),
            Text("System Status",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: statusTile("Pump", localPumpOn)),
              const SizedBox(width: 12),
              Expanded(child: statusTile("Fan", localFanOn)),
            ],
          ),
        ]),
      ),
    );
  }

  Widget statusTile(String label, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: [
        Text(label),
        const SizedBox(height: 6),
        Text(
          active ? "ON" : "OFF",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: active ? Colors.green : Colors.grey,
          ),
        )
      ]),
    );
  }

  // ================= DEVICE CONTROLS =================

  Widget deviceControlCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Device Controls",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text("Automatic or manual control of devices"),
          const SizedBox(height: 16),

          /// AUTO / MANUAL SWITCH
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Control Mode",
                  style: TextStyle(fontWeight: FontWeight.w600)),
              Row(children: [
                Text(localAutoMode ? "AUTO" : "MANUAL"),
                Switch(
                  value: localAutoMode,
                  activeThumbColor: Colors.green,
                  onChanged: esp32Service.wifiConnected ? (value) async {
                    setState(() => localAutoMode = value);
                    if (value) {
                      await esp32Service.setAutoMode();
                    } else {
                      await esp32Service.setManualMode();
                    }
                  } : null,
                ),
              ])
            ],
          ),

          const Divider(height: 24),

          /// PUMP
          deviceToggle(
            icon: Icons.water,
            title: "Water Pump",
            subtitle:
                localPumpOn ? "Pump running (manual)" : "Pump stopped (manual)",
            value: localPumpOn,
            enabled: !localAutoMode && esp32Service.wifiConnected,
            onChanged: (v) async {
              setState(() => localPumpOn = v);
              await esp32Service.toggleDevice("pump");
            },
          ),

          /// FAN
          deviceToggle(
            icon: Icons.air,
            title: "Ventilation Fan",
            subtitle: localFanOn ? "Fan running (manual)" : "Fan stopped (manual)",
            value: localFanOn,
            enabled: !localAutoMode && esp32Service.wifiConnected,
            onChanged: (v) async {
              setState(() => localFanOn = v);
              await esp32Service.toggleDevice("fan");
            },
          ),
        ]),
      ),
    );
  }

  Widget deviceToggle({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required bool enabled,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        Icon(icon, color: enabled ? Colors.green : Colors.grey),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(subtitle,
                    style: TextStyle(
                        color: enabled ? Colors.black54 : Colors.grey)),
              ]),
        ),
        Switch(
          value: value,
          onChanged: enabled ? onChanged : null,
          activeThumbColor: Colors.green,
        )
      ]),
    );
  }

  // ================= WIFI CARD =================

  Widget wifiConnectionCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: const [
            Icon(Icons.wifi, color: Colors.green),
            SizedBox(width: 8),
            Text("Wi-Fi Connection",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 8),
          const Text("ESP32 Access Point connection"),
          const SizedBox(height: 12),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text("Connected Device"),
            subtitle: Text("ESP32 Hydroponics (192.168.4.1)"),
          )
        ]),
      ),
    );
  }
}
