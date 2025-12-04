import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Beautiful line chart showing earnings over the last 7 days
class EarningsChart extends StatelessWidget {
  const EarningsChart({
    super.key,
    required this.earningsData,
    this.onTap,
  });

  final List<double> earningsData;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Ensure we have exactly 7 data points
    final List<double> chartData = earningsData.length == 7
        ? earningsData
        : List<double>.filled(7, 0);

    // Debug: Print earnings data
    debugPrint('EarningsChart: data = $chartData');
    debugPrint('EarningsChart: maxY = ${_calculateMaxY(chartData)}');

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: _calculateInterval(chartData),
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: DesignTokens.borderSubtle,
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  if (value.toInt() >= 0 && value.toInt() < days.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        days[value.toInt()],
                        style: TextStyle(
                          color: DesignTokens.textMuted,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: _calculateInterval(chartData),
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '₹${value.toInt()}',
                    style: TextStyle(
                      color: DesignTokens.textMuted,
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: false,
          ),
          minX: 0,
          maxX: 6,
          minY: 0,
          maxY: _calculateMaxY(chartData),
          lineBarsData: [
            LineChartBarData(
              spots: _generateSpots(chartData),
              isCurved: true,
              gradient: LinearGradient(
                colors: [
                  DesignTokens.primary,
                  DesignTokens.primary.withValues(alpha: 0.7),
                ],
              ),
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 6,
                    color: DesignTokens.surface,
                    strokeWidth: 3,
                    strokeColor: DesignTokens.primary,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    DesignTokens.primary.withValues(alpha: 0.25),
                    DesignTokens.primary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                return touchedBarSpots.map((barSpot) {
                  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  final day = days[barSpot.x.toInt()];
                  return LineTooltipItem(
                    '$day\n₹${barSpot.y.toStringAsFixed(0)}',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  );
                }).toList();
              },
              tooltipPadding: const EdgeInsets.all(8),
              getTooltipColor: (touchedSpot) => DesignTokens.primary,
            ),
            handleBuiltInTouches: true,
            getTouchLineStart: (data, index) => 0,
            touchCallback: (event, response) {
              if (event is FlTapUpEvent) {
                onTap?.call();
              }
            },
          ),
        ),
        duration: const Duration(milliseconds: 250),
      ),
    );
  }

  List<FlSpot> _generateSpots(List<double> data) {
    return List.generate(
      data.length,
      (index) => FlSpot(index.toDouble(), data[index]),
    );
  }

  double _calculateMaxY(List<double> data) {
    if (data.isEmpty) return 1000;
    final max = data.reduce((a, b) => a > b ? a : b);
    if (max == 0) return 1000;
    return (max * 1.2).ceilToDouble();
  }

  double _calculateInterval(List<double> data) {
    final maxY = _calculateMaxY(data);
    final interval = (maxY / 4).ceilToDouble();
    return interval > 0 ? interval : 250;
  }
}
