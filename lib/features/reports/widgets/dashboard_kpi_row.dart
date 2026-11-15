import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/shared/widgets/kpi_card.dart';

class DashboardKpiRow extends ConsumerWidget {
  const DashboardKpiRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive columns: 4 on wide desktop, 2 on medium
        final isWide = constraints.maxWidth >= 900;

        final kpis = [
          KpiCard(
            icon: Icons.point_of_sale_outlined,
            label: "Today's Sales",
            value: '\$14,820.50',
            trendPercent: 14.2,
            trendSubtitle: 'vs. yesterday (\$12,980)',
            iconColor: colors.primary,
            iconBackgroundColor: colors.primary.withValues(alpha: 0.12),
          ),
          KpiCard(
            icon: Icons.receipt_long_outlined,
            label: 'Transactions',
            value: '142',
            trendPercent: 8.4,
            trendSubtitle: 'Avg basket: \$104.37',
            iconColor: const Color(0xFF1E88E5),
            iconBackgroundColor: const Color(0xFF1E88E5).withValues(alpha: 0.12),
          ),
          KpiCard(
            icon: Icons.trending_up,
            label: 'Gross Profit',
            value: '\$5,631.80',
            trendPercent: 5.2,
            trendSubtitle: '38.0% avg gross margin',
            iconColor: colors.success,
            iconBackgroundColor: colors.success.withValues(alpha: 0.12),
          ),
          KpiCard(
            icon: Icons.credit_score_outlined,
            label: 'Outstanding Credit',
            value: '\$12,850.00',
            trendPercent: -3.5,
            trendSubtitle: '-\$450 collected this cycle',
            iconColor: colors.warning,
            iconBackgroundColor: colors.warning.withValues(alpha: 0.12),
          ),
        ];

        if (isWide) {
          return Row(
            children: [
              for (int i = 0; i < kpis.length; i++) ...[
                if (i > 0) const SizedBox(width: 16),
                Expanded(child: kpis[i]),
              ],
            ],
          );
        } else {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: kpis[0]),
                  const SizedBox(width: 16),
                  Expanded(child: kpis[1]),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: kpis[2]),
                  const SizedBox(width: 16),
                  Expanded(child: kpis[3]),
                ],
              ),
            ],
          );
        }
      },
    );
  }
}
