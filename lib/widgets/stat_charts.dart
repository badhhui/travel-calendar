import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../theme/app_theme.dart';

class TrendLineChart extends StatelessWidget {
  const TrendLineChart({
    super.key,
    required this.values,
    this.xLabelBuilder,
    this.bottomInterval = 5,
  });

  final Map<int, double> values;
  final String Function(double value, int length)? xLabelBuilder;
  final double bottomInterval;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.values.fold<double>(0, math.max);
    final maxY = math.max(1000.0, (maxValue * 1.2).ceilToDouble());
    final spots = [
      for (final entry in values.entries)
        FlSpot(entry.key.toDouble(), entry.value),
    ];
    return LineChart(
      LineChartData(
        minX: 1,
        maxX: values.length.toDouble(),
        minY: 0,
        maxY: maxY,
        lineTouchData: const LineTouchData(enabled: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppColors.border,
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              interval: maxY / 5,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                axisSide: meta.axisSide,
                child: Text(
                  value == 0 ? '0' : value.toStringAsFixed(0),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: bottomInterval,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final unit = value.toInt();
                if (unit == 1 ||
                    unit % bottomInterval == 0 ||
                    unit == values.length) {
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      xLabelBuilder?.call(value, values.length) ?? '5-$unit',
                      style:
                          const TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: AppColors.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary.withOpacity(0.08),
            ),
          ),
        ],
      ),
    );
  }
}

class DistributionDonutChart extends StatelessWidget {
  const DistributionDonutChart({
    super.key,
    required this.items,
  });

  final List<DistributionItem> items;

  static const colors = [
    AppColors.primary,
    AppColors.teal,
    AppColors.warning,
    AppColors.slate,
    AppColors.purple,
  ];

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(
        child: Text('暂无分布数据', style: TextStyle(color: AppColors.muted)),
      );
    }
    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 42,
        sections: [
          for (var index = 0; index < items.length; index++)
            PieChartSectionData(
              value: items[index].days.toDouble(),
              color: colors[index % colors.length],
              title: '',
              radius: 28,
            ),
        ],
      ),
    );
  }
}
