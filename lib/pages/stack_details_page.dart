import 'package:flutter/material.dart';
import 'package:ietp/widgets/water_level_indicator.dart';
import 'package:ietp/services/esp32_service.dart';
import 'package:ietp/services/shelf_timer_service.dart';
import 'package:provider/provider.dart';
import '../models/stack_mode.dart';

class StackDetailsPage extends StatelessWidget {
  final StackModel stack;

  const StackDetailsPage({
    super.key,
    required this.stack,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer2<Esp32Service, ShelfTimerService>(
      builder: (context, esp32Service, timerService, child) {
        final isConnected = esp32Service.wifiConnected;
        String formatValue(String value) => isConnected ? value : '---';
        final elapsed = timerService.getElapsed(stack.shelf);
        final days = elapsed.inDays;
        final hours = elapsed.inHours % 24;
        final minutes = elapsed.inMinutes % 60;

        return Scaffold(
          appBar: AppBar(
            foregroundColor: Colors.green,
            title: Text("Shelf ${stack.shelf} - ${stack.stage}"),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------------- IMAGE ----------------
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    "assets/images/microgreens.jpg",
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),

                // ---------------- GROWTH TIMELINE ----------------
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.schedule),
                            SizedBox(width: 8),
                            Text(
                              "Growth Timeline",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            timeBox(
                              "Days",
                              days.toString(),
                              Colors.green,
                            ),
                            timeBox(
                              "Hours",
                              hours.toString(),
                              Colors.green,
                            ),
                            timeBox(
                              "Minutes",
                              minutes.toString(),
                              Colors.green,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ---------------- SENSOR READINGS ----------------
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.sensors),
                            SizedBox(width: 8),
                            Text(
                              "Sensor Readings",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        sensorRow(
                          Icons.thermostat,
                          "Temperature",
                          formatValue("${esp32Service.temperature} °C"),
                          Colors.green.shade400,
                        ),
                        sensorRow(
                          Icons.water_drop,
                          "Humidity",
                          formatValue("${esp32Service.humidity} %"),
                          Colors.green.shade500,
                        ),
                        sensorRow(
                          Icons.grass,
                          "Soil Moisture",
                          formatValue("${esp32Service.moisture} %"),
                          Colors.green.shade600,
                        ),
                        const SizedBox(height: 20),

                        const Text(
                          "Water Container Level",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        WaterLevelIndicator(level: isConnected ? esp32Service.waterPercent / 100.0 : 0.0),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------- HELPERS ----------------

  static Widget timeBox(
    String label,
    String value,
    Color color,
  ) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(label),
        ],
      ),
    );
  }

  static Widget sensorRow(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: TextStyle(fontWeight: FontWeight.w500))),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
