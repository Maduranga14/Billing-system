import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/utils/formatters.dart';
import 'package:pos_system/features/pos/providers/pos_providers.dart';
import 'package:pos_system/features/pos/widgets/payment_modal.dart';
import 'package:pos_system/features/pos/widgets/payment/payment_success_dialog.dart';
import 'package:pos_system/models/customer.dart';
import 'package:pos_system/models/product.dart';
import 'package:pos_system/models/unit_option.dart';
import 'package:pos_system/models/variant.dart';

void main() {
  group('PaymentModal & Checkout Flow', () {
    late Product testProduct;
    late Customer contractorCustomer;

    setUp(() {
      const pcUnit = UnitOption(
        name: 'pcs',
        qtyInBaseUnit: 1.0,
        retailPrice: 50.00,
        contractorPrice: 40.00,
      );

      final v = Variant(
        id: 'var-1',
        name: 'Standard',
        sku: 'TEST-01',
        barcode: '123456',
        unitOptions: const [pcUnit],
        stockQuantity: 100,
        costPrice: 20.00,
      );

      testProduct = Product(
        id: 'prod-1',
        name: 'Angle Grinder 850W',
        categoryId: 'power_tools',
        categoryName: 'Power Tools',
        icon: Icons.build,
        variants: [v],
      );

      contractorCustomer = const Customer(
        id: 'cust-apex',
        name: 'Apex Construction',
        phone: '+65 9123 4567',
        email: 'billing@apex.sg',
        company: 'Apex Construction Pte Ltd',
        type: CustomerType.contractor,
        priceTier: PriceTier.contractor,
        creditLimit: 5000.0,
        balance: 1000.0, // available credit = 4000.0
      );
    });

    testWidgets('PaymentModal renders Total Due, method grid, and cash keypad', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final container = ProviderContainer();
      container.read(cartProvider.notifier).addProduct(testProduct, quantity: 2);
      final total = container.read(cartTotalProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PaymentModal()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Top Total Due
      expect(find.text('TOTAL DUE'), findsOneWidget);
      expect(find.text(Formatters.currency(total)), findsWidgets);

      // Payment Method tiles
      expect(find.text('Cash'), findsWidgets);
      expect(find.text('Card'), findsOneWidget);
      expect(find.text('PayNow QR'), findsOneWidget);
      expect(find.text('Bank Transfer'), findsOneWidget);
      expect(find.text('On Account'), findsOneWidget);

      // Cash section: keypad and quick buttons
      expect(find.text('Amount Received'), findsOneWidget);
      expect(find.text('Exact'), findsOneWidget);
      expect(find.text('\$50'), findsOneWidget);
      expect(find.text('\$100'), findsOneWidget);
      expect(find.text('Change Due'), findsOneWidget);

      expect(find.textContaining('Complete Sale'), findsOneWidget);
    });

    testWidgets('Cash payment: Quick Exact button enables Complete Sale with 0 change', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final container = ProviderContainer();
      container.read(cartProvider.notifier).addProduct(testProduct, quantity: 2);
      final total = container.read(cartTotalProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PaymentModal()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap "Exact" quick button
      await tester.tap(find.text('Exact'));
      await tester.pumpAndSettle();

      // Amount received should match total
      expect(find.text(Formatters.currency(total)), findsWidgets);
      expect(find.text('Complete Sale (${Formatters.currency(total)})'), findsOneWidget);

      // Tap Complete Sale
      await tester.tap(find.text('Complete Sale (${Formatters.currency(total)})'));
      await tester.pumpAndSettle();

      // Should show success dialog
      expect(find.byType(PaymentSuccessDialog), findsOneWidget);
      expect(find.text('Sale Completed!'), findsOneWidget);
      expect(find.text('New Sale'), findsOneWidget);

      // Cart should be cleared
      expect(container.read(cartProvider), isEmpty);
    });

    testWidgets('Split payment flow: Add Cash \$50, then Card remaining, complete sale', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final container = ProviderContainer();
      container.read(cartProvider.notifier).addProduct(testProduct, quantity: 2);
      final total = container.read(cartTotalProvider);
      final remainingAfter50 = total - 50.0;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PaymentModal()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Enter $50 cash using quick button
      await tester.tap(find.text('\$50'));
      await tester.pumpAndSettle();

      // Tap "Add Payment ($50.00)"
      await tester.tap(find.text('Add Payment (\$50.00)'));
      await tester.pumpAndSettle();

      // Split payments should show remaining
      expect(find.text('Remaining: ${Formatters.currency(remainingAfter50)}'), findsOneWidget);

      // 2. Switch to Card
      await tester.tap(find.text('Card'));
      await tester.pumpAndSettle();

      // Tap Add Payment for remaining
      await tester.tap(find.text('Add Payment (${Formatters.currency(remainingAfter50)})'));
      await tester.pumpAndSettle();

      // Should now show Fully Paid
      expect(find.text('Fully Paid ✓'), findsOneWidget);
      expect(find.text('Complete Sale (${Formatters.currency(total)})'), findsOneWidget);

      // Complete Sale
      await tester.tap(find.text('Complete Sale (${Formatters.currency(total)})'));
      await tester.pumpAndSettle();

      expect(find.byType(PaymentSuccessDialog), findsOneWidget);
      expect(container.read(cartProvider), isEmpty);
    });

    testWidgets('On Account: Walk-in customer blocked with warning banner', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final container = ProviderContainer();
      container.read(cartProvider.notifier).addProduct(testProduct, quantity: 1);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PaymentModal()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap On Account
      await tester.tap(find.text('On Account'));
      await tester.pumpAndSettle();

      // Should show warning banner
      expect(find.text('No Credit Facility'), findsOneWidget);
      expect(find.textContaining('Walk-in customer has no credit facility'), findsOneWidget);

      // Complete sale should be disabled
      final completeBtn = tester.widget<ElevatedButton>(find.byType(ElevatedButton).last);
      expect(completeBtn.onPressed, isNull);
    });

    testWidgets('On Account: Contractor within limit is approved', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final container = ProviderContainer();
      container.read(selectedCustomerProvider.notifier).selectCustomer(contractorCustomer);
      container.read(cartProvider.notifier).addProduct(testProduct, quantity: 2);
      final total = container.read(cartTotalProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PaymentModal()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap On Account
      await tester.tap(find.text('On Account'));
      await tester.pumpAndSettle();

      // Verify contractor stats
      expect(find.text('Credit Facility Approved'), findsOneWidget);
      expect(find.text(Formatters.currency(contractorCustomer.creditLimit)), findsOneWidget);
      expect(find.text(Formatters.currency(contractorCustomer.availableCredit)), findsOneWidget);

      // Complete sale is enabled
      expect(find.text('Complete Sale (${Formatters.currency(total)})'), findsOneWidget);
    });

    testWidgets('PayNow QR renders placeholder QR and merchant details', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final container = ProviderContainer();
      container.read(cartProvider.notifier).addProduct(testProduct, quantity: 1);
      final total = container.read(cartTotalProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PaymentModal()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap PayNow QR
      await tester.tap(find.text('PayNow QR'));
      await tester.pumpAndSettle();

      expect(find.text('UEN: 202312345M'), findsOneWidget);
      expect(find.text('ProBuild Hardware & Tools Pte Ltd'), findsOneWidget);
      expect(find.text('PayNow Amount: ${Formatters.currency(total)}'), findsOneWidget);
    });
  });
}
