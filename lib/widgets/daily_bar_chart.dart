import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/date_service.dart';

class DailyBarChart extends StatelessWidget {
  final Map<String, double> dailyData;
  final int year;
  final int month;

  const DailyBarChart({
    super.key,
    required this.dailyData,
    required this.year,
    required this.month,
  });

  @override
  Widget build(BuildContext context) {
    final days = DateService.daysInMonth(year, month);
    if (days == 0) return const SizedBox.shrink();

    final maxAmount = dailyData.values.isEmpty
        ? 1.0
        : dailyData.values.reduce((a, b) => a > b ? a : b);

    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '每日收入',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 200,
          child: Padding(
            padding: const EdgeInsets.only(
              left: 16,
              right: 16,
              top: 8,
              bottom: 4,
            ),
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxAmount * 1.2,
                minY: 0,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final day = group.x.toInt();
                      final amount = rod.toY;
                      return BarTooltipItem(
                        '${month}月${day}日\n${DateService.formatAmount(amount)}',
                        TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        final day = value.toInt();
                        // 只显示第1天和每隔几天的标签
                        if (day == 1 ||
                            day == days ||
                            (day % 5 == 0 && day > 0)) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '$day',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) {
                          return Text(
                            '0',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          );
                        }
                        if (value >= 1000) {
                          return Text(
                            '${(value / 1000).toStringAsFixed(0)}k',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          );
                        }
                        return Text(
                          value.toInt().toString(),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxAmount * 1.2 / 4,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey.withOpacity(0.15),
                      strokeWidth: 1,
                    );
                  },
                ),
                barGroups: List.generate(days, (index) {
                  final day = index + 1;
                  final dateStr =
                      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
                  final amount = dailyData[dateStr] ?? 0.0;

                  return BarChartGroupData(
                    x: day,
                    barRods: [
                      BarChartRodData(
                        toY: amount > 0 ? amount : 0.01, // 保证可见
                        color: amount > 0
                            ? _barColor(amount, maxAmount)
                            : Colors.transparent,
                        width: days > 20 ? 6 : 10,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(3),
                          topRight: Radius.circular(3),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
        if (dailyData.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                '本月暂无数据',
                style: TextStyle(color: Colors.grey[500], fontSize: 14),
              ),
            ),
          ),
      ],
    );
  }

  Color _barColor(double amount, double max) {
    final ratio = amount / max;
    if (ratio < 0.3) return Colors.green.withOpacity(0.5);
    if (ratio < 0.6) return Colors.green.withOpacity(0.7);
    return Colors.green;
  }
}
