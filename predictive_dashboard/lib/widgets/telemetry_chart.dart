import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class TelemetrySeries {
  final String label;
  final String unit;
  final Color color;
  final List<double> history;

  TelemetrySeries({
    required this.label,
    required this.unit,
    required this.color,
    required this.history,
  });
}

/// One big "Live Telemetry" panel with chips to flip between sensors,
/// instead of stacking a separate chart per metric. Keeps the dashboard
/// from turning into a wall of charts while still surfacing all readings.
class TelemetryChart extends StatefulWidget {
  final List<TelemetrySeries> series;

  const TelemetryChart({super.key, required this.series});

  @override
  State<TelemetryChart> createState() => _TelemetryChartState();
}

class _TelemetryChartState extends State<TelemetryChart> {
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final current = widget.series[selected];
    final history = current.history;

    final minY = history.isEmpty
        ? 0.0
        : history.reduce((a, b) => a < b ? a : b) - 2;
    final maxY = history.isEmpty
        ? 100.0
        : history.reduce((a, b) => a > b ? a : b) + 2;
    final interval = (maxY - minY) / 4 == 0 ? 1.0 : (maxY - minY) / 4;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF131A2B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                "LIVE TELEMETRY",
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white38,
                ),
              ),
              const Spacer(),
              if (history.isNotEmpty)
                Text(
                  "${history.last.toStringAsFixed(1)} ${current.unit}",
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: current.color,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (int i = 0; i < widget.series.length; i++) _chip(i),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 220,
            child: history.length < 2
                ? Center(
                    child: Text(
                      "Collecting data…",
                      style: TextStyle(color: Colors.white.withOpacity(0.3)),
                    ),
                  )
                : LineChart(
                    LineChartData(
                      minY: minY,
                      maxY: maxY,
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: interval,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: Colors.white.withOpacity(0.05),
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 42,
                            interval: interval,
                            getTitlesWidget: (value, meta) => Text(
                              value.toStringAsFixed(0),
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white30,
                              ),
                            ),
                          ),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: [
                            for (int i = 0; i < history.length; i++)
                              FlSpot(i.toDouble(), history[i]),
                          ],
                          isCurved: true,
                          color: current.color,
                          barWidth: 3,
                          dotData: FlDotData(
                            show: true,
                            checkToShowDot: (spot, bar) =>
                                spot.x == history.length - 1,
                            getDotPainter: (spot, percent, bar, index) =>
                                FlDotCirclePainter(
                              radius: 5,
                              color: current.color,
                              strokeWidth: 3,
                              strokeColor: current.color.withOpacity(0.3),
                            ),
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                current.color.withOpacity(0.28),
                                current.color.withOpacity(0.0),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(int index) {
    final s = widget.series[index];
    final isSelected = index == selected;
    return GestureDetector(
      onTap: () => setState(() => selected = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? s.color.withOpacity(0.16)
              : Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? s.color : Colors.white12,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: s.color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              s.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.white54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
