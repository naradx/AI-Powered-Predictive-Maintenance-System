import 'dart:async';
import 'package:flutter/material.dart';

import '../models/sensor_data.dart';
import '../services/api_service.dart';
import '../widgets/metric_tile.dart';
import '../widgets/telemetry_chart.dart';
import '../widgets/health_gauge.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService apiService = ApiService();

  SensorData? sensorData;
  Timer? timer;
  bool loading = true;
  String errorMessage = "";

  final List<double> airTempHistory = [];
  final List<double> processTempHistory = [];
  final List<double> rpmHistory = [];
  final List<double> torqueHistory = [];
  final List<double> toolWearHistory = [];

  static const int maxPoints = 24;

  @override
  void initState() {
    super.initState();
    loadData();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => loadData());
  }

  Future<void> loadData() async {
    try {
      final data = await apiService.fetchSensorData();
      if (!mounted) return;

      setState(() {
        sensorData = data;
        _push(airTempHistory, data.airTemperature);
        _push(processTempHistory, data.processTemperature);
        _push(rpmHistory, data.rpm.toDouble());
        _push(torqueHistory, data.torque);
        _push(toolWearHistory, data.toolWear.toDouble());
        loading = false;
        errorMessage = "";
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        errorMessage = e.toString();
      });
    }
  }

  void _push(List<double> list, double value) {
    list.add(value);
    if (list.length > maxPoints) list.removeAt(0);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Color healthColor() {
    if (sensorData == null) return Colors.grey;
    if (sensorData!.health >= 80) return const Color(0xFF2DD4BF);
    if (sensorData!.health >= 50) return const Color(0xFFFBBF24);
    return const Color(0xFFF87171);
  }

  bool get isFailure => sensorData?.prediction == 1;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0F1C),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage.isNotEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF0A0F1C),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, color: Colors.white38, size: 40),
                const SizedBox(height: 12),
                Text(
                  "Can't reach the prediction service.\n$errorMessage",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final data = sensorData!;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1C),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(data),
              const SizedBox(height: 28),
              _buildHero(data),
              const SizedBox(height: 28),
              const Text(
                "MACHINE READINGS",
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white38,
                ),
              ),
              const SizedBox(height: 14),
              _buildMetricGrid(data),
              const SizedBox(height: 28),
              TelemetryChart(
                series: [
                  TelemetrySeries(
                    label: "Air Temp",
                    unit: "°C",
                    color: const Color(0xFFF87171),
                    history: airTempHistory,
                  ),
                  TelemetrySeries(
                    label: "Process Temp",
                    unit: "°C",
                    color: const Color(0xFFFB923C),
                    history: processTempHistory,
                  ),
                  TelemetrySeries(
                    label: "RPM",
                    unit: "rpm",
                    color: const Color(0xFF60A5FA),
                    history: rpmHistory,
                  ),
                  TelemetrySeries(
                    label: "Torque",
                    unit: "Nm",
                    color: const Color(0xFFA78BFA),
                    history: torqueHistory,
                  ),
                  TelemetrySeries(
                    label: "Tool Wear",
                    unit: "min",
                    color: const Color(0xFF34D399),
                    history: toolWearHistory,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildFooter(data),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(SensorData data) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "PHYSICAL AI · PREDICTIVE MAINTENANCE",
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 2,
                  color: Colors.white.withOpacity(0.35),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Machine Dashboard",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _LiveDot(),
              const SizedBox(width: 8),
              Text(
                data.status.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHero(SensorData data) {
    final color = healthColor();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF131A2B),
            Color.lerp(const Color(0xFF131A2B), color, 0.08)!,
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          HealthGauge(health: data.health, color: color),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: (isFailure
                      ? const Color(0xFFF87171)
                      : const Color(0xFF2DD4BF))
                  .withOpacity(0.12),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isFailure ? Icons.warning_amber_rounded : Icons.verified,
                  color: isFailure
                      ? const Color(0xFFF87171)
                      : const Color(0xFF2DD4BF),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  isFailure
                      ? "FAILURE RISK DETECTED"
                      : "SYSTEM OPERATING NORMALLY",
                  style: TextStyle(
                    color: isFailure
                        ? const Color(0xFFF87171)
                        : const Color(0xFF2DD4BF),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "State: ${data.machineState}",
            style: const TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricGrid(SensorData data) {
    final tiles = [
      MetricTile(
        label: "Air Temp",
        value: data.airTemperature.toStringAsFixed(1),
        unit: "°C",
        icon: Icons.thermostat,
        color: const Color(0xFFF87171),
        history: airTempHistory,
      ),
      MetricTile(
        label: "Process Temp",
        value: data.processTemperature.toStringAsFixed(1),
        unit: "°C",
        icon: Icons.local_fire_department,
        color: const Color(0xFFFB923C),
        history: processTempHistory,
      ),
      MetricTile(
        label: "RPM",
        value: data.rpm.toString(),
        unit: "rpm",
        icon: Icons.speed,
        color: const Color(0xFF60A5FA),
        history: rpmHistory,
      ),
      MetricTile(
        label: "Torque",
        value: data.torque.toStringAsFixed(1),
        unit: "Nm",
        icon: Icons.build,
        color: const Color(0xFFA78BFA),
        history: torqueHistory,
      ),
      MetricTile(
        label: "Tool Wear",
        value: data.toolWear.toString(),
        unit: "min",
        icon: Icons.handyman,
        color: const Color(0xFF34D399),
        history: toolWearHistory,
      ),
      MetricTile(
        label: "Prediction",
        value: isFailure ? "FAILURE" : "NORMAL",
        icon: Icons.psychology,
        color: isFailure ? const Color(0xFFF87171) : const Color(0xFF2DD4BF),
        history: const [],
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 900 ? 3 : 2;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: columns,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.5,
          children: tiles,
        );
      },
    );
  }

  Widget _buildFooter(SensorData data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF131A2B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          const Icon(Icons.access_time, color: Colors.white38, size: 18),
          const SizedBox(width: 10),
          const Text(
            "Last updated",
            style: TextStyle(color: Colors.white38, fontSize: 13),
          ),
          const Spacer(),
          Text(
            data.timestamp,
            style: const TextStyle(
              fontFamily: 'monospace',
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small pulsing dot next to the status pill so the header reads as "live"
/// even between the 1-second polling ticks.
class _LiveDot extends StatefulWidget {
  const _LiveDot();

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.3, end: 1.0).animate(controller),
      child: const Icon(Icons.circle, color: Color(0xFF2DD4BF), size: 10),
    );
  }
}
