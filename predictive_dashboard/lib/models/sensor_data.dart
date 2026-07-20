class SensorData {
  final double airTemperature;
  final double processTemperature;
  final int rpm;
  final double torque;
  final int toolWear;

  final int prediction;
  final double health;

  final String machineState;
  final String status;
  final String timestamp;

  SensorData({
    required this.airTemperature,
    required this.processTemperature,
    required this.rpm,
    required this.torque,
    required this.toolWear,
    required this.prediction,
    required this.health,
    required this.machineState,
    required this.status,
    required this.timestamp,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      airTemperature: (json["Air_Temperature"] as num).toDouble(),
      processTemperature: (json["Process_Temperature"] as num).toDouble(),
      rpm: json["RPM"],
      torque: (json["Torque"] as num).toDouble(),
      toolWear: json["Tool_Wear"],

      prediction: json["Prediction"],
      health: (json["Health"] as num).toDouble(),

      machineState: json["Machine_State"],
      status: json["Status"],
      timestamp: json["Timestamp"],
    );
  }
}