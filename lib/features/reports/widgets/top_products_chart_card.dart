import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/features/reports/providers/dashboard_providers.dart';
import 'package:pos_system/shared/widgets/app_card.dart';

class TopProductsChartCard extends ConsumerWidget {
  const TopProductsChartCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final topProducts = ref.watch(topProductsDataProvider);

    final maxRevenue = topProducts.isNotEmpty ? topProducts.first.revenue : 1.0;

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
                    Icon(Icons.leaderboard_outlined, color: colors.primary, size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Top 10 Products by Revenue',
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
                'Volume & Units',
                style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Horizontal Bars List or Empty State
          if (topProducts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bar_chart_outlined, size: 48, color: colors.textSecondary.withValues(alpha: 0.5)),
                    const SizedBox(height: 12),
                    Text('No Sales Data Yet', style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text('Top moving hardware products will be ranked here.', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: topProducts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
              final item = topProducts[index];
              final ratio = (item.revenue / maxRevenue).clamp(0.0, 1.0);
              final isTop3 = item.rank <= 3;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row with Rank, Name, Category, Units and Revenue
                  Row(
                    children: [
                      // Rank Badge
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: isTop3
                              ? colors.primary.withValues(alpha: 0.15)
                              : colors.inputBackground,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: isTop3 ? colors.primary : colors.borderLight,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '#${item.rank}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isTop3 ? colors.primary : colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Product Name
                      Expanded(
                        child: Text(
                          item.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: colors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Units & Revenue
                      Text(
                        '${item.unitsSold} sold  •  ',
                        style: TextStyle(color: colors.textSecondary, fontSize: 11),
                      ),
                      Text(
                        '\$${item.revenue.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Horizontal Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Stack(
                      children: [
                        Container(
                          height: 6,
                          width: double.infinity,
                          color: colors.inputBackground,
                        ),
                        FractionallySizedBox(
                          widthFactor: ratio,
                          child: Container(
                            height: 6,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isTop3
                                    ? [colors.primary, const Color(0xFFFFB300)]
                                    : [colors.charcoal, colors.charcoalLight],
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
