import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:wifi_iot/wifi_iot.dart';
import 'dart:convert';

class Esp32Service extends ChangeNotifier {
  String baseUrl = "http://192.168.4.1";

  // ===== Device states =====
  bool pumpOn = false;
  bool fanOn = false;
  bool autoMode = true;
  bool wifiConnected = false;

  double temperature = 0;
  double humidity = 0;
  int moisture = 0;
  int waterPercent = 0;

  String? lastError;
  Timer? _timer;

  // WiFi scanning
  bool isScanning = false;
  List<String> availableNetworks = [];

  /// Start periodic polling of ESP32
  void startMonitoring() {
    _checkConnection(); // initial check
    _timer = Timer.periodic(const Duration(seconds: 2), (_) async {
      await fetchData();
    });
  }

  /// Stop monitoring
  void stopMonitoring() {
    _timer?.cancel();
  }

  /// Check if ESP32 is reachable
  Future<void> _checkConnection() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/data")).timeout(const Duration(seconds: 2));
      wifiConnected = response.statusCode == 200;
      lastError = null;
    } catch (e) {
      wifiConnected = false;
      if (e is SocketException) {
        lastError = "Network error: Unable to reach ESP32";
      } else if (e is TimeoutException) {
        lastError = "Connection timeout";
      } else {
        lastError = "Connection error: $e";
      }
    }
    notifyListeners();
  }

  /// Fetch current data from ESP32
  Future<void> fetchData() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/data")).timeout(const Duration(seconds: 2));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        // Update states
        pumpOn = data['pump'] == "ON";
        fanOn = data['fan'] == "ON";
        autoMode = (data['pump_mode'] == "AUTO" && data['fan_mode'] == "AUTO");
        temperature = data['temp']?.toDouble() ?? 0;
        humidity = data['hum']?.toDouble() ?? 0;
        moisture = data['moisture_value'] ?? 0;
        waterPercent = data['water_percent'] ?? 0;

        wifiConnected = true;
        lastError = null;
      } else {
        wifiConnected = false;
        lastError = "HTTP ${response.statusCode}: ${response.reasonPhrase}";
      }
    } catch (e) {
      wifiConnected = false;
      if (e is SocketException) {
        lastError = "Network error: Unable to reach ESP32";
      } else if (e is TimeoutException) {
        lastError = "Connection timeout";
      } else if (e is FormatException) {
        lastError = "Invalid response format from ESP32";
      } else {
        lastError = "Connection error: $e";
      }
    }
    notifyListeners();
  }

  /// Toggle device manually (pump or fan)
  Future<bool> toggleDevice(String dev) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/toggle?dev=$dev")).timeout(const Duration(seconds: 2));
      if (response.statusCode == 200) {
        // After toggling, refresh data
        await fetchData();
        lastError = null;
        return true;
      } else {
        lastError = "Failed to toggle $dev: HTTP ${response.statusCode}";
        return false;
      }
    } catch (e) {
      lastError = "Error toggling $dev: $e";
      return false;
    }
  }

  /// Set ESP32 to AUTO mode
  Future<bool> setAutoMode() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/auto")).timeout(const Duration(seconds: 2));
      if (response.statusCode == 200) {
        // Reset local manual states
        pumpOn = false;
        fanOn = false;
        autoMode = true;
        lastError = null;
        notifyListeners();
        return true;
      } else {
        lastError = "Failed to set auto mode: HTTP ${response.statusCode}";
        return false;
      }
    } catch (e) {
      lastError = "Error setting auto mode: $e";
      return false;
    }
  }

  /// Set ESP32 to MANUAL mode
  Future<bool> setManualMode() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/manual")).timeout(const Duration(seconds: 2));
      if (response.statusCode == 200) {
        autoMode = false;
        lastError = null;
        notifyListeners();
        return true;
      } else {
        lastError = "Failed to set manual mode: HTTP ${response.statusCode}";
        return false;
      }
    } catch (e) {
      lastError = "Error setting manual mode: $e";
      return false;
    }
  }

  /// Toggle between AUTO and MANUAL mode
  Future<void> toggleMode() async {
    if (autoMode) {
      await setManualMode();
    } else {
      await setAutoMode();
    }
  }

  /// Get elapsed time for a shelf (stub implementation)
  Duration getShelfElapsed(int shelfNumber) {
    // For now, return a fixed duration since this is a simple monitor
    return const Duration(days: 0, hours: 5, minutes: 30);
  }

  /// Start new cycle for a shelf (stub implementation)
  void startNewCycle(int shelfNumber) {
    // Stub - could be implemented to reset timers
    notifyListeners();
  }

  /// Remove shelf (stub implementation)
  void removeShelf(int shelfNumber) {
    // Stub - could be implemented to manage multiple shelves
    notifyListeners();
  }

  /// Update the base URL for ESP32 connection
  void updateBaseUrl(String newUrl) {
    baseUrl = newUrl;
    notifyListeners();
  }

  /// Scan for available WiFi networks
  Future<void> scanWifiNetworks() async {
    isScanning = true;
    lastError = null;
    notifyListeners();

    try {
      bool isEnabled = await WiFiForIoTPlugin.isEnabled();
      if (!isEnabled) {
        lastError = "WiFi is not enabled";
        isScanning = false;
        notifyListeners();
        return;
      }

      List<WifiNetwork> networks = await WiFiForIoTPlugin.loadWifiList();
      availableNetworks = networks
          .where((network) => network.ssid != null && network.ssid!.isNotEmpty)
          .map((network) => network.ssid!)
          .toSet() // Remove duplicates
          .toList();
    } catch (e) {
      lastError = "Failed to scan WiFi networks: $e";
      availableNetworks = [];
    }

    isScanning = false;
    notifyListeners();
  }
}
