class StackModel {
  int shelf;
  DateTime startTime;
  double temperature;
  double humidity;
  int moisture;
  bool pumpOn;
  bool fanOn;
  String stage;
  double waterLevel;

  StackModel({
    required this.shelf,
    required this.startTime,
    this.temperature = 0,
    this.humidity = 0,
    this.moisture = 0,
    this.pumpOn = false,
    this.fanOn = false,
    this.stage = "Growing",
    this.waterLevel = 0,
  });

  // Duration get elapsed => DateTime.now().difference(startTime); // deprecated
}
