import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/features/reports/models/dashboard_data.dart';
import 'package:pos_system/features/reports/providers/dashboard_providers.dart';
import 'package:pos_system/shared/widgets/app_card.dart';

class SalesTrendChartCard extends ConsumerWidget {
  const SalesTrendChartCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final period = ref.watch(salesTrendPeriodProvider);
    final dataPoints = ref.watch(currentSalesTrendProvider);

    final totalSales = dataPoints.fold<double>(0.0, (acc, item) => acc + item.amount);
    final isHourly = period == SalesTrendPeriod.hourly;

    final maxY = dataPoints.fold<double>(0.0, (max, p) => p.amount > max ? p.amount : max) * 1.25;

    final spots = [
      for (int i = 0; i < dataPoints.length; i++)
        FlSpot(i.toDouble(), dataPoints[i].amount),
    ];

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Title, Total, and Hourly/Daily Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.show_chart, color: colors.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Sales Velocity Trend',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${isHourly ? "Today's" : "7-Day"} Gross Volume: \$${totalSales.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Hourly / Daily Segmented Toggle
              Container(
                decoration: BoxDecoration(
                  color: colors.inputBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colors.borderLight),
                ),
                padding: const EdgeInsets.all(3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildToggleItem(
                      context,
                      label: 'Hourly',
                      isSelected: isHourly,
                      onTap: () => ref.read(salesTrendPeriodProvider.notifier).setPeriod(SalesTrendPeriod.hourly),
                    ),
                    _buildToggleItem(
                      context,
                      label: 'Daily',
                      isSelected: !isHourly,
                      onTap: () => ref.read(salesTrendPeriodProvider.notifier).setPeriod(SalesTrendPeriod.daily),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Line Chart or Empty State
          if (dataPoints.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.show_chart, size: 48, color: colors.textSecondary.withValues(alpha: 0.5)),
                    const SizedBox(height: 12),
                    Text('No Sales Data Available', style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text('Transaction velocity trend will show when sales occur.', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 240,
              child: LineChart(
              LineChartData(
                minX: 0,
                maxX: (dataPoints.length - 1).toDouble(),
                minY: 0,
                maxY: maxY > 0 ? maxY : 5000,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: isHourly ? 1000 : 5000,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: colors.borderLight.withValues(alpha: 0.6),
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      interval: isHourly ? 1000 : 5000,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) return const SizedBox.shrink();
                        final kVal = (value / 1000).toStringAsFixed(0);
                        return Text(
                          '\$${kVal}k',
                          style: TextStyle(color: colors.textSecondary, fontSize: 11),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= dataPoints.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            dataPoints[index].label,
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.35,
                    color: colors.primary,
                    barWidth: 3.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4.5,
                          color: colors.cardBackground,
                          strokeWidth: 2.5,
                          strokeColor: colors.primary,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          colors.primary.withValues(alpha: 0.28),
                          colors.primary.withValues(alpha: 0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => colors.charcoal,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final idx = spot.x.toInt();
                        final p = dataPoints[idx];
                        return LineTooltipItem(
                          '${p.label}\n\$${p.amount.toStringAsFixed(2)}\n${p.transactions} orders',
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colors = context.appColors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? colors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}
