import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/connection_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/controls_page.dart';
import 'services/esp32_service.dart';
import 'services/shelf_timer_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final shelfTimer = ShelfTimerService();
  await shelfTimer.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<Esp32Service>(
          create: (_) {
            final esp32 = Esp32Service();
            esp32.startMonitoring(); // start polling ESP32
            return esp32;
          },
        ),
        ChangeNotifierProvider<ShelfTimerService>(
          create: (_) => shelfTimer,
        ),
      ],
      child: const HydroGrowApp(),
    ),
  );
}

class HydroGrowApp extends StatelessWidget {
  const HydroGrowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HydroGrow Monitor',
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF0F4F0),
        primaryColor: Colors.green,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      ),
      home: const DashboardPage(), // or ControlsPage / DashboardPage
    );
  }
}