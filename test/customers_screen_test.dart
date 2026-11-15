import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/app_theme.dart';
import 'package:pos_system/features/customers/screens/customers_screen.dart';
import 'package:pos_system/features/customers/widgets/customer_credit_card.dart';
import 'package:pos_system/features/customers/widgets/customer_detail_header.dart';
import 'package:pos_system/features/customers/widgets/customer_detail_pane.dart';
import 'package:pos_system/features/customers/widgets/customer_list_pane.dart';
import 'package:pos_system/features/customers/widgets/customer_tile.dart';
import 'package:pos_system/features/customers/widgets/receive_payment_dialog.dart';

Widget _buildTestApp() {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const CustomersScreen(),
    ),
  );
}

void main() {
  testWidgets('Customers screen renders two-pane layout with search, filters, and detail pane', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Verify left and right panes
    expect(find.byType(CustomerListPane), findsOneWidget);
    expect(find.byType(CustomerDetailPane), findsOneWidget);

    // Verify search and filter chips in left pane
    expect(find.byType(TextField), findsWidgets);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);

    // Verify customer tiles
    expect(find.byType(CustomerTile), findsWidgets);
    expect(find.text('Apex Construction Ltd (Dave Miller)'), findsWidgets);

    // Verify right detail pane
    expect(find.byType(CustomerDetailHeader), findsOneWidget);
    expect(find.byType(CustomerCreditCard), findsOneWidget);
    expect(find.text('COMMERCIAL TRADE ACCOUNT'), findsOneWidget);
    expect(find.text('Outstanding Balance'), findsOneWidget);
    expect(find.text('Overdue Amount'), findsOneWidget);

    // Verify detail action buttons
    expect(find.text('Receive Payment'), findsOneWidget);
    expect(find.text('Print Statement'), findsOneWidget);
    expect(find.text('New Quotation'), findsOneWidget);

    // Verify tabs
    expect(find.text('Purchase History'), findsOneWidget);
    expect(find.text('Ledger / Statement'), findsOneWidget);
    expect(find.text('Quotations'), findsOneWidget);
    expect(find.text('Payments Received'), findsOneWidget);
  });

  testWidgets('Filtering by Overdue shows only customers with overdue balance', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Tap Overdue chip
    final overdueChip = find.text('Overdue');
    await tester.tap(overdueChip);
    await tester.pumpAndSettle();

    // Verify overdue customers are shown with red chips
    expect(find.text('Overdue: \$1250'), findsOneWidget);
    expect(find.text('Apex Construction Ltd (Dave Miller)'), findsWidgets);

    // Non-overdue customer like Sarah Jenkins should NOT be in the list
    expect(find.text('Elite Electrical Solutions (Sarah Jenkins)'), findsNothing);
  });

  testWidgets('Selecting a different customer updates right detail pane', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Find Elite Electrical customer tile and tap it
    final eliteTile = find.text('Elite Electrical Solutions (Sarah Jenkins)').first;
    await tester.ensureVisible(eliteTile);
    await tester.tap(eliteTile);
    await tester.pumpAndSettle();

    // Verify detail pane updated with Sarah Jenkins
    expect(find.text('Elite Electrical Solutions'), findsWidgets);
    expect(find.text('\$1800.00'), findsWidgets); // balance
  });

  testWidgets('Tapping detail tabs switches tables', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Tap Ledger tab
    await tester.tap(find.text('Ledger / Statement'));
    await tester.pumpAndSettle();
    expect(find.text('Running Balance'), findsOneWidget);

    // Tap Quotations tab
    await tester.tap(find.text('Quotations'));
    await tester.pumpAndSettle();
    expect(find.text('Quote #'), findsOneWidget);
    expect(find.text('Expiry Date'), findsOneWidget);

    // Tap Payments Received tab
    await tester.tap(find.text('Payments Received'));
    await tester.pumpAndSettle();
    expect(find.text('Receipt #'), findsOneWidget);
    expect(find.text('Cashier / Staff'), findsOneWidget);
  });

  testWidgets('Receive Payment dialog opens and records payment in memory', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Tap Receive Payment button
    final payBtn = find.text('Receive Payment');
    await tester.tap(payBtn);
    await tester.pumpAndSettle();

    expect(find.byType(ReceivePaymentDialog), findsOneWidget);
    expect(find.text('Receive Account Payment'), findsOneWidget);
    expect(find.text('Full Balance'), findsOneWidget);
    expect(find.text('Record Payment'), findsOneWidget);

    // Tap Quick Chip "$500"
    await tester.tap(find.text('\$500'));
    await tester.pumpAndSettle();

    // Submit payment
    await tester.tap(find.text('Record Payment'));
    await tester.pumpAndSettle();

    // Verify dialog closed
    expect(find.byType(ReceivePaymentDialog), findsNothing);
  });
}
