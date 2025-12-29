import 'package:flutter/material.dart';
import 'package:ietp/models/stack_mode.dart';
import 'package:ietp/pages/connection_page.dart';
import 'package:ietp/pages/controls_page.dart';
import 'package:ietp/services/esp32_service.dart';
import 'package:ietp/services/shelf_timer_service.dart';
import 'package:provider/provider.dart';
import '../widgets/stack_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final esp32Service = context.watch<Esp32Service>();
    final timerService = context.watch<ShelfTimerService>();

    final stacks = [
      StackModel(
        shelf: 1,
        startTime: DateTime.now().subtract(const Duration(
          days: 0,
          hours: 5,
          minutes: 30,
        )),
        stage: "Growing",
        temperature: esp32Service.temperature,
        humidity: esp32Service.humidity,
        moisture: esp32Service.moisture,
        pumpOn: esp32Service.pumpOn,
        fanOn: esp32Service.fanOn,
        waterLevel: esp32Service.waterPercent / 100.0,
      ),
      StackModel(
        shelf: 2,
        startTime: DateTime.now().subtract(const Duration(
          days: 1,
          hours: 2,
          minutes: 10,
        )),
        stage: "Growing",
        temperature: esp32Service.temperature,
        humidity: esp32Service.humidity,
        moisture: esp32Service.moisture,
        pumpOn: esp32Service.pumpOn,
        fanOn: esp32Service.fanOn,
        waterLevel: esp32Service.waterPercent / 100.0,
      ),
      StackModel(
        shelf: 3,
        startTime: DateTime.now().subtract(const Duration(
          days: 2,
          hours: 6,
          minutes: 45,
        )),
        stage: "Growing",
        temperature: esp32Service.temperature,
        humidity: esp32Service.humidity,
        moisture: esp32Service.moisture,
        pumpOn: esp32Service.pumpOn,
        fanOn: esp32Service.fanOn,
        waterLevel: esp32Service.waterPercent / 100.0,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.green,
        title: const Text("HydroGrow Monitor"),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Chip(
              avatar: Icon(
                esp32Service.wifiConnected ? Icons.link : Icons.link_off,
                size: 16,
              ),
              label: Text(esp32Service.wifiConnected ? "Connected" : "Disconnected"),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: stacks.length,
        itemBuilder: (context, index) {
          return StackCard(
            stack: stacks[index],
            elapsed: timerService.getElapsed(stacks[index].shelf),
            onStartNew: () => timerService.startNewCycle(stacks[index].shelf),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0, // DashboardPage is index 0
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          switch (index) {
            case 0:
              // Already on DashboardPage
              break;
            case 1:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const ControlsPage(),
                ),
              );
              break;
            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const ConnectionPage(),
                ),
              );
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.tune),
            label: "Control",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.wifi),
            label: "Connection",
          ),
        ],
      ),
    );
  }
}



// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   Map<String, dynamic> data = {};
//   Timer? timer;

//   @override
//   void initState() {
//     super.initState();
//     fetchData(); // fetch immediately
//     timer = Timer.periodic(const Duration(seconds: 2), (_) => fetchData());
//   }

//   @override
//   void dispose() {
//     timer?.cancel();
//     super.dispose();
//   }

//   Future<void> fetchData() async {
//     try {
//       final response = await http.get(Uri.parse('http://192.168.4.1/data'));
//       if (response.statusCode == 200) {
//         setState(() {
//           data = jsonDecode(response.body);
//         });
//       }
//     } catch (e) {
//       // Handle network errors silently
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // return Scaffold(
//     //   appBar: AppBar(
//     //     title: const Text('Hydroponics Monitor'),
//     //     actions: [
//     //       IconButton(
//     //         icon: const Icon(Icons.settings),
//     //         onPressed: () {
//     //           Navigator.push(
//     //             context,
//     //             MaterialPageRoute(builder: (_) => const ControlsPage()),
//     //           );
//     //         },
//     //       )
//     //     ],
//     //   ),
//     //   body: data.isEmpty
//     //       ? const Center(child: CircularProgressIndicator())
//     //       : Padding(
//     //           padding: const EdgeInsets.all(16.0),
//     //           child: Column(
//     //             children: [
//     //               sensorCard('Water', data['water'] ?? '---'),
//     //               sensorCard('Moisture', '${data['moisture_status'] ?? '---'} (${data['moisture_value'] ?? 0})'),
//     //               sensorCard('Temperature', '${data['temp'] ?? 0} °C'),
//     //               sensorCard('Humidity', '${data['hum'] ?? 0} %'),
//     //               sensorCard('Pump', '${data['pump'] ?? 'OFF'} (${data['pump_mode'] ?? 'AUTO'})'),
//     //               sensorCard('Fan', '${data['fan'] ?? 'OFF'} (${data['fan_mode'] ?? 'AUTO'})'),
//     //             ],
//     //           ),
//     //         ),
//     // );
//     final stacks = [
//       StackModel(
//         shelf: 1,
//         startTime: DateTime.now().subtract(const Duration(
//           days: 0,
//           hours: 5,
//           minutes: 30,
//         )),
//         stage: "Growing",
//         temperature: 24.5,
//         humidity: 78,
//         moisture: 85,
//         pumpOn: true,
//         fanOn: false,
//       ),
//       StackModel(
//         shelf: 2,
//         startTime: DateTime.now().subtract(const Duration(
//           days: 1,
//           hours: 2,
//           minutes: 10,
//         )),
//         stage: "Growing",
//         temperature: 25.1,
//         humidity: 75,
//         moisture: 91,
//         pumpOn: false,
//         fanOn: true,
//       ),
//       StackModel(
//         shelf: 3,
//         startTime: DateTime.now().subtract(const Duration(
//           days: 2,
//           hours: 6,
//           minutes: 45,
//         )),
//         stage: "Growing",
//         temperature: 23.8,
//         humidity: 80,
//         moisture: 88,
//         pumpOn: true,
//         fanOn: true,
//       ),
//     ];

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("HydroGrow Monitor"),
//         actions: [
//          const Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Chip(
//               avatar: const Icon(
//                 Icons.link_off,
//                 size: 16,
//               ),
//               label: const Text("Disconnected"),
//             ),
//           ),
//         ],
//       ),
//       body: ListView.builder(
//         padding: const EdgeInsets.all(16),
//         itemCount: stacks.length,
//         itemBuilder: (context, index) {
//           return StackCard(
//             stack: stacks[index],
//           );
//         },
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: 0, // DashboardPage is index 0
//         onTap: (index) {
//           switch (index) {
//             case 0:
//               // Already on DashboardPage
//               break;
//             case 1:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => const ControlsPage(),
//                 ),
//               );
//               break;
//             case 2:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => const ConnectionPage(),
//                 ),
//               );
//               break;
//           }
//         },
//         items: const [
//           BottomNavigationBarItem(
//             icon: Icon(Icons.dashboard),
//             label: "Dashboard",
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.tune),
//             label: "Control",
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.link),
//             label: "Connection",
//           ),
//         ],
//       ),
//     );
//   }

//   Widget sensorCard(String title, String value) {
//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       child: ListTile(
//         title: Text(title),
//         trailing: Text(value),
//       ),
//     );
//   }
// }
