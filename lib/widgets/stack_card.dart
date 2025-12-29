import 'package:flutter/material.dart';
import 'package:ietp/pages/stack_details_page.dart';
import 'package:ietp/widgets/seonsor_box.dart';
import 'package:ietp/services/esp32_service.dart';
import 'package:provider/provider.dart';
import '../models/stack_mode.dart';
// import '../pages/stack_detail_page.dart';
// import '../widgets/sensor_box.dart';

class StackCard extends StatelessWidget {
  final StackModel stack;
  final Duration elapsed;
  final VoidCallback? onStartNew;
  const StackCard(
      {super.key, required this.stack, required this.elapsed, this.onStartNew});
  Widget timeBox(String label, String value, Color color) {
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

  @override
  Widget build(BuildContext context) {
    final esp32Service = context.watch<Esp32Service>();
    final isConnected = esp32Service.wifiConnected;
    final days = elapsed.inDays;
    final hours = elapsed.inHours % 24;
    final minutes = elapsed.inMinutes % 60;

    String formatValue(String value) => isConnected ? value : '---';

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Shelf ${stack.shelf}",
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                
                color: Colors.grey.shade300,
                height: 180,
                child: const Center(child: Icon(Icons.image, size: 60)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                timeBox("Days", days.toString(), Colors.green),
                timeBox("Hours", hours.toString(), Colors.green),
                timeBox("Minutes", minutes.toString(), Colors.yellow),
              ],
            ),
            const SizedBox(height: 12),
            SensorBox(
                icon: Icons.thermostat,
                label: "Temperature",
                value: formatValue("${stack.temperature} °C"),
                color: Colors.green.shade400),
            SensorBox(
                icon: Icons.water_drop,
                label: "Humidity",
                value: formatValue("${stack.humidity} %"),
                color: Colors.green.shade500),
            SensorBox(
                icon: Icons.grass,
                label: "Soil Moisture",
                value: formatValue("${stack.moisture} %"),
                color: Colors.green.shade600),
            SensorBox(
                icon: Icons.local_drink,
                label: "Water Level",
                value: formatValue("${(stack.waterLevel * 100).toInt()} %"),
                color: Colors.green.shade700),
            const SizedBox(height: 12),
            Row(
              children: [
                Chip(
                  avatar: Icon(Icons.flash_on,
                      color: stack.pumpOn ? Colors.green : Colors.grey),
                  label: Text("Pump: ${stack.pumpOn ? "ON" : "OFF"}"),
                  backgroundColor: stack.pumpOn
                      ? Colors.green.withOpacity(0.15)
                      : Colors.grey.shade200,
                ),
                const SizedBox(width: 12),
                Chip(
                  avatar: Icon(Icons.air,
                      color: stack.fanOn ? Colors.green : Colors.grey),
                  label: Text("Fan: ${stack.fanOn ? "ON" : "OFF"}"),
                  backgroundColor: stack.fanOn
                      ? Colors.green.withOpacity(0.15)
                      : Colors.grey.shade200,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.visibility, color: Colors.green),
                    label: Text("Details", style: TextStyle(color: Colors.green)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.green),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => StackDetailsPage(stack: stack)));
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    label:const Text("Start New"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      elevation: 4,
                      shadowColor: Colors.green.shade200,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: onStartNew,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
