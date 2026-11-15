import 'package:flutter/material.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/features/reports/widgets/category_donut_chart_card.dart';
import 'package:pos_system/features/reports/widgets/dashboard_kpi_row.dart';
import 'package:pos_system/features/reports/widgets/dashboard_top_bar.dart';
import 'package:pos_system/features/reports/widgets/low_stock_alerts_card.dart';
import 'package:pos_system/features/reports/widgets/recent_transactions_table.dart';
import 'package:pos_system/features/reports/widgets/sales_trend_chart_card.dart';
import 'package:pos_system/features/reports/widgets/top_products_chart_card.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          // Top Row: Title, Date Range Picker, and Export Button
          const DashboardTopBar(),

          // Scrollable Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 1050;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top KPI Cards: Today's Sales, Transactions, Gross Profit, Outstanding Credit
                      const DashboardKpiRow(),
                      const SizedBox(height: 20),

                      // Middle Row: Sales Trend (60%) & Category Donut (40%)
                      if (isWide)
                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: SalesTrendChartCard(),
                            ),
                            SizedBox(width: 20),
                            Expanded(
                              flex: 4,
                              child: CategoryDonutChartCard(),
                            ),
                          ],
                        )
                      else ...[
                        const SalesTrendChartCard(),
                        const SizedBox(height: 20),
                        const CategoryDonutChartCard(),
                      ],
                      const SizedBox(height: 20),

                      // Next Row: Top 10 Products Bar Chart & Low-Stock Alerts
                      if (isWide)
                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: TopProductsChartCard(),
                            ),
                            SizedBox(width: 20),
                            Expanded(
                              flex: 5,
                              child: LowStockAlertsCard(),
                            ),
                          ],
                        )
                      else ...[
                        const TopProductsChartCard(),
                        const SizedBox(height: 20),
                        const LowStockAlertsCard(),
                      ],
                      const SizedBox(height: 20),

                      // Bottom: Recent Transactions Table
                      const RecentTransactionsTable(),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Alias for ManagerDashboardScreen
typedef ManagerDashboardScreen = ReportsScreen;
