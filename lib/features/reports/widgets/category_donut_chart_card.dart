import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/features/reports/models/dashboard_data.dart';
import 'package:pos_system/features/reports/providers/dashboard_providers.dart';
import 'package:pos_system/shared/widgets/app_card.dart';

class CategoryDonutChartCard extends ConsumerStatefulWidget {
  const CategoryDonutChartCard({super.key});

  @override
  ConsumerState<CategoryDonutChartCard> createState() => _CategoryDonutChartCardState();
}

class _CategoryDonutChartCardState extends ConsumerState<CategoryDonutChartCard> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final categoryData = ref.watch(categorySalesDataProvider);

    final totalAmount = categoryData.fold<double>(0.0, (acc, item) => acc + item.amount);

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.pie_chart_outline, color: colors.primary, size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Sales by Category',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '8 Categories',
                style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (categoryData.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.pie_chart_outline, size: 48, color: colors.textSecondary.withValues(alpha: 0.5)),
                    const SizedBox(height: 12),
                    Text('No Sales in Selected Period', style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text('Category breakdown will render as sales are made.', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            )
          else ...[
            // Donut Chart + Center Total Label
            SizedBox(
              height: 170,
              child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    pieTouchData: PieTouchData(
                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              pieTouchResponse == null ||
                              pieTouchResponse.touchedSection == null) {
                            _touchedIndex = -1;
                            return;
                          }
                          _touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                        });
                      },
                    ),
                    borderData: FlBorderData(show: false),
                    sectionsSpace: 3,
                    centerSpaceRadius: 48,
                    sections: List.generate(categoryData.length, (i) {
                      final isTouched = i == _touchedIndex;
                      final fontSize = isTouched ? 14.0 : 11.0;
                      final radius = isTouched ? 34.0 : 28.0;
                      final item = categoryData[i];

                      return PieChartSectionData(
                        color: item.color,
                        value: item.amount,
                        title: '${item.percentage.toStringAsFixed(0)}%',
                        radius: radius,
                        titleStyle: TextStyle(
                          fontSize: fontSize,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        showTitle: item.percentage >= 8.0,
                      );
                    }),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _touchedIndex != -1 && _touchedIndex < categoryData.length
                          ? categoryData[_touchedIndex].categoryName
                          : 'Total',
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _touchedIndex != -1 && _touchedIndex < categoryData.length
                          ? '\$${categoryData[_touchedIndex].amount.toStringAsFixed(0)}'
                          : '\$${(totalAmount / 1000).toStringAsFixed(1)}k',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Categories Legend Grid
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (int i = 0; i < categoryData.length; i++)
                _buildLegendItem(context, categoryData[i], isHighlighted: i == _touchedIndex),
            ],
          ),
          ],
        ],
      ),
    );
  }

  Widget _buildLegendItem(BuildContext context, CategorySalesData item, {required bool isHighlighted}) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isHighlighted ? item.color.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isHighlighted ? item.color : colors.borderLight.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: item.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            item.categoryName,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '${item.percentage.toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
