import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/sensor_data.dart';

class ApiService {

  static const String baseUrl = "http://127.0.0.1:8000";

  Future<SensorData> fetchSensorData() async {

    final response = await http.get(
      Uri.parse("$baseUrl/predict"),
    );

    if (response.statusCode == 200) {

      return SensorData.fromJson(
        jsonDecode(response.body),
      );

    } else {

      throw Exception("Failed to load sensor data");

    }
  }
}