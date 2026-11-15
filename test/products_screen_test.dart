import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/app_theme.dart';
import 'package:pos_system/features/products/screens/products_screen.dart';
import 'package:pos_system/features/products/widgets/adjust_stock_dialog.dart';
import 'package:pos_system/features/products/widgets/edit_drawer/product_edit_drawer.dart';
import 'package:pos_system/features/products/widgets/print_label_dialog.dart';
import 'package:pos_system/features/products/widgets/products_data_table.dart';
import 'package:pos_system/features/products/widgets/products_top_bar.dart';

Widget _buildTestApp() {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const ProductsScreen(),
    ),
  );
}

void main() {
  testWidgets('Products screen renders top bar and data table headers', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Verify Top Bar widgets
    expect(find.byType(ProductsTopBar), findsOneWidget);
    expect(find.text('Add Product'), findsOneWidget);
    expect(find.text('Low stock only'), findsOneWidget);
    expect(find.byType(TextField), findsWidgets);

    // Verify Data Table
    expect(find.byType(ProductsDataTable), findsOneWidget);
    expect(find.text('Thumbnail'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('SKU'), findsOneWidget);
    expect(find.text('Barcode'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Stock'), findsOneWidget);
    expect(find.text('Cost'), findsOneWidget);
    expect(find.text('Retail Price'), findsOneWidget);
    expect(find.text('Contractor Price'), findsOneWidget);
    expect(find.text('Actions'), findsOneWidget);
  });

  testWidgets('Clicking Add Product opens Edit Drawer with all 6 tabs', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Click "+ Add Product"
    final addButton = find.text('Add Product');
    expect(addButton, findsOneWidget);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    // Verify Edit Drawer opened
    expect(find.byType(ProductEditDrawer), findsOneWidget);
    expect(find.text('Add New Product'), findsOneWidget);

    // Verify all 6 tabs are present
    expect(find.text('Basic Info'), findsOneWidget);
    expect(find.text('Variants'), findsOneWidget);
    expect(find.text('Units & Conv.'), findsOneWidget);
    expect(find.text('Pricing Tiers'), findsOneWidget);
    expect(find.text('Stock & Reorder'), findsOneWidget);
    expect(find.text('Serial/Warranty'), findsOneWidget);

    // Switch to Variants tab
    await tester.tap(find.text('Variants'));
    await tester.pumpAndSettle();
    expect(find.text('Product Variants (1)'), findsOneWidget);

    // Switch to Units & Conv. tab
    await tester.tap(find.text('Units & Conv.'));
    await tester.pumpAndSettle();
    expect(find.text('Units & Packaging'), findsOneWidget);

    // Switch to Pricing Tiers tab
    await tester.tap(find.text('Pricing Tiers'));
    await tester.pumpAndSettle();
    expect(find.text('Base Pricing & Margins'), findsOneWidget);
    expect(find.text('Retail Gross Margin'), findsOneWidget);

    // Switch to Stock & Reorder tab
    await tester.tap(find.text('Stock & Reorder'));
    await tester.pumpAndSettle();
    expect(find.text('Stock Levels & Physical Location'), findsOneWidget);

    // Switch to Serial/Warranty tab
    final serialTab = find.text('Serial/Warranty');
    await tester.ensureVisible(serialTab);
    await tester.tap(serialTab);
    await tester.pumpAndSettle();
    expect(find.text('Individual Serial Number Tracking'), findsOneWidget);

    // Close the drawer
    final closeBtn = find.byIcon(Icons.close);
    await tester.tap(closeBtn.first);
    await tester.pumpAndSettle();
  });

  testWidgets('Adjust Stock dialog opens and can submit adjustments', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Find and tap an Adjust Stock icon button in the table
    final adjustBtn = find.byTooltip('Adjust Stock').first;
    await tester.ensureVisible(adjustBtn);
    await tester.tap(adjustBtn);
    await tester.pumpAndSettle();

    expect(find.byType(AdjustStockDialog), findsOneWidget);
    expect(find.text('Adjust Stock'), findsOneWidget);
    expect(find.text('Reason for Adjustment'), findsOneWidget);
    expect(find.text('Confirm Adjustment'), findsOneWidget);

    // Confirm adjustment
    await tester.tap(find.text('Confirm Adjustment'));
    await tester.pumpAndSettle();

    expect(find.byType(AdjustStockDialog), findsNothing);
  });

  testWidgets('Print Label dialog opens with preview and copy stepper', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Find and tap a Print Label icon button in the table
    final printBtn = find.byTooltip('Print Label').first;
    await tester.ensureVisible(printBtn);
    await tester.tap(printBtn);
    await tester.pumpAndSettle();

    expect(find.byType(PrintLabelDialog), findsOneWidget);
    expect(find.text('Print Shelf / Barcode Label'), findsOneWidget);
    expect(find.text('ACE HARDWARE & TOOLS'), findsOneWidget);
    expect(find.text('Print Now'), findsOneWidget);

    // Increase copies
    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    // Print
    await tester.tap(find.text('Print Now'));
    await tester.pumpAndSettle();

    expect(find.byType(PrintLabelDialog), findsNothing);
  });
}
