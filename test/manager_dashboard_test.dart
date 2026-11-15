import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/app_theme.dart';
import 'package:pos_system/features/reports/screens/reports_screen.dart';
import 'package:pos_system/features/reports/widgets/category_donut_chart_card.dart';
import 'package:pos_system/features/reports/widgets/dashboard_kpi_row.dart';
import 'package:pos_system/features/reports/widgets/dashboard_top_bar.dart';
import 'package:pos_system/features/reports/widgets/low_stock_alerts_card.dart';
import 'package:pos_system/features/reports/widgets/recent_transactions_table.dart';
import 'package:pos_system/features/reports/widgets/sales_trend_chart_card.dart';
import 'package:pos_system/features/reports/widgets/top_products_chart_card.dart';

Widget _buildTestApp() {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const ReportsScreen(),
    ),
  );
}

void main() {
  testWidgets('Manager dashboard renders all sections, KPIs, charts, and table', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // 1. Top bar with date picker and export
    expect(find.byType(DashboardTopBar), findsOneWidget);
    expect(find.text('Manager Dashboard'), findsOneWidget);
    expect(find.text('Export Report'), findsOneWidget);

    // 2. Four KPI cards
    expect(find.byType(DashboardKpiRow), findsOneWidget);
    expect(find.text("Today's Sales"), findsOneWidget);
    expect(find.text('Transactions'), findsOneWidget);
    expect(find.text('Gross Profit'), findsOneWidget);
    expect(find.text('Outstanding Credit'), findsOneWidget);

    // 3. Middle row charts
    expect(find.byType(SalesTrendChartCard), findsOneWidget);
    expect(find.text('Sales Velocity Trend'), findsOneWidget);
    expect(find.text('Hourly'), findsOneWidget);
    expect(find.text('Daily'), findsOneWidget);

    expect(find.byType(CategoryDonutChartCard), findsOneWidget);
    expect(find.text('Sales by Category'), findsOneWidget);

    // 4. Next row: Top products and low-stock alerts
    expect(find.byType(TopProductsChartCard), findsOneWidget);
    expect(find.text('Top 10 Products by Revenue'), findsOneWidget);

    expect(find.byType(LowStockAlertsCard), findsOneWidget);
    expect(find.text('Low-Stock Alerts'), findsOneWidget);
    expect(find.text('Create PO'), findsWidgets);

    // 5. Bottom table: Recent transactions
    expect(find.byType(RecentTransactionsTable), findsOneWidget);
    expect(find.text('Recent Transactions'), findsOneWidget);
    expect(find.text('Receipt No.'), findsOneWidget);
    expect(find.text('Payment Method'), findsOneWidget);
  });

  testWidgets('Hourly/Daily toggle switches sales trend data', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Default is Hourly
    expect(find.text("Today's Gross Volume: \$14820.50"), findsOneWidget);

    // Tap Daily
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();

    // Verify 7-Day volume is shown
    expect(find.text('7-Day Gross Volume: \$97760.50'), findsOneWidget);

    // Tap Hourly back
    await tester.tap(find.text('Hourly'));
    await tester.pumpAndSettle();
    expect(find.text("Today's Gross Volume: \$14820.50"), findsOneWidget);
  });

  testWidgets('Create PO button opens dialog and confirms purchase order', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Find first Create PO button
    final createPoBtn = find.text('Create PO').first;
    await tester.ensureVisible(createPoBtn);
    await tester.tap(createPoBtn);
    await tester.pumpAndSettle();

    // Verify PO Dialog
    expect(find.text('Create Purchase Order'), findsOneWidget);
    expect(find.text('Reorder Quantity:'), findsOneWidget);
    expect(find.text('Confirm & Create PO'), findsOneWidget);

    // Tap Confirm & Create PO
    await tester.tap(find.text('Confirm & Create PO'));
    await tester.pumpAndSettle();

    // Dialog is dismissed
    expect(find.text('Create Purchase Order'), findsNothing);
  });

  testWidgets('Export Report button shows notification feedback', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Tap Export Report
    await tester.tap(find.text('Export Report'));
    await tester.pump();

    // SnackBar appears
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
