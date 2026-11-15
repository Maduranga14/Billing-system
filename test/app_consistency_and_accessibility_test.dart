import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/core/theme/app_colors.dart';
import 'package:pos_system/core/theme/app_theme.dart';
import 'package:pos_system/data/mock/mock_users.dart';
import 'package:pos_system/features/auth/providers/auth_providers.dart';
import 'package:pos_system/features/auth/screens/close_shift_screen.dart';
import 'package:pos_system/features/auth/screens/login_screen.dart';
import 'package:pos_system/features/auth/screens/open_shift_screen.dart';
import 'package:pos_system/features/customers/widgets/customer_detail_pane.dart';
import 'package:pos_system/features/customers/widgets/tabs/customer_ledger_tab.dart';
import 'package:pos_system/features/customers/widgets/tabs/customer_payments_tab.dart';
import 'package:pos_system/features/customers/widgets/tabs/customer_purchases_tab.dart';
import 'package:pos_system/features/customers/widgets/tabs/customer_quotations_tab.dart';
import 'package:pos_system/features/products/widgets/products_data_table.dart';
import 'package:pos_system/features/reports/models/dashboard_data.dart';
import 'package:pos_system/features/reports/providers/dashboard_providers.dart';
import 'package:pos_system/features/reports/screens/reports_screen.dart';
import 'package:pos_system/features/reports/widgets/low_stock_alerts_card.dart';
import 'package:pos_system/features/reports/widgets/recent_transactions_table.dart';
import 'package:pos_system/features/reports/widgets/top_products_chart_card.dart';
import 'package:pos_system/models/customer.dart';
import 'package:pos_system/shared/widgets/keyboard_shortcuts_dialog.dart';

class MockEmptyLowStockNotifier extends LowStockAlertsNotifier {
  @override
  List<LowStockAlertItem> build() => const [];
}

Widget _buildWrapper({
  required Widget child,
  ThemeMode mode = ThemeMode.light,
  Size size = const Size(1280, 720),
  ProviderContainer? container,
}) {
  final targetContainer = container ??
      ProviderContainer(
        overrides: [],
      );

  if (container == null) {
    targetContainer.read(currentUserProvider.notifier).setUser(mockUsers.first);
    targetContainer.read(currentShiftProvider.notifier).openShift(
          user: mockUsers.first,
          startingCashFloat: 200.0,
        );
  }

  return UncontrolledProviderScope(
    container: targetContainer,
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: mode,
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Theme Consistency & Dark Mode Tests', () {
    test('Light and Dark color extensions have proper contrasting values', () {
      final light = AppColorsExtension.light;
      final dark = AppColorsExtension.dark;

      expect(light.cardBackground, equals(Colors.white));
      expect(dark.cardBackground, isNot(equals(Colors.white)));
      expect(dark.cardBackground, equals(const Color(0xFF1C262B)));

      expect(light.textPrimary, equals(const Color(0xFF263238)));
      expect(dark.textPrimary, equals(const Color(0xFFECEFF1)));

      expect(light.safetyOrange, equals(dark.safetyOrange));
    });

    testWidgets('App renders correctly in dark theme without styling crash', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _buildWrapper(
          mode: ThemeMode.dark,
          child: const LoginScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Select Staff Member'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Viewport Layout & Overflow Verification (1280x720 up to 1920x1080)', () {
    for (final size in [const Size(1280, 720), const Size(1920, 1080)]) {
      final resLabel = '${size.width.toInt()}x${size.height.toInt()}';

      testWidgets('LoginScreen fits at $resLabel without overflow', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(_buildWrapper(child: const LoginScreen(), size: size));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Select Staff Member'), findsOneWidget);
      });

      testWidgets('OpenShiftScreen fits at $resLabel without overflow', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(_buildWrapper(child: const OpenShiftScreen(), size: size));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Open Register Shift'), findsOneWidget);
      });

      testWidgets('CloseShiftScreen fits at $resLabel without overflow', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(_buildWrapper(child: const CloseShiftScreen(), size: size));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Close Shift & Reconcile'), findsOneWidget);
      });

      testWidgets('ReportsScreen fits at $resLabel without overflow', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(_buildWrapper(child: const ReportsScreen(), size: size));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Manager Dashboard'), findsOneWidget);
      });
    }
  });

  group('Loading, Empty, and Error States Verification', () {
    testWidgets('ProductsDataTable renders empty state message', (tester) async {
      await tester.pumpWidget(
        _buildWrapper(
          child: ProductsDataTable(
            products: const [],
            onEdit: (_) {},
            onPrintLabel: (_) {},
            onAdjustStock: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No products match your criteria'), findsOneWidget);
    });

    testWidgets('CustomerDetailPane renders empty prompt when customer is null', (tester) async {
      await tester.pumpWidget(
        _buildWrapper(
          child: const CustomerDetailPane(customer: null),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Select a customer to view account details'), findsOneWidget);
    });

    testWidgets('Customer sub-tabs render empty states for new customer', (tester) async {
      const dummyCustomer = Customer(
        id: 'CUST-EMPTY',
        name: 'Empty Walk-in',
        company: 'None',
        email: 'empty@test.com',
        phone: '555-0000',
        priceTier: PriceTier.retail,
      );

      await tester.pumpWidget(
        _buildWrapper(
          child: Column(
            children: const [
              Expanded(child: CustomerPurchasesTab(customer: dummyCustomer)),
              Expanded(child: CustomerLedgerTab(customer: dummyCustomer)),
              Expanded(child: CustomerQuotationsTab(customer: dummyCustomer)),
              Expanded(child: CustomerPaymentsTab(customer: dummyCustomer)),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Purchase History'), findsOneWidget);
      expect(find.text('No Ledger Entries'), findsOneWidget);
      expect(find.text('No Active Quotations'), findsOneWidget);
      expect(find.text('No Payments Recorded'), findsOneWidget);
    });

    testWidgets('TopProductsChartCard and LowStockAlertsCard render empty states', (tester) async {
      final container = ProviderContainer(
        overrides: [
          topProductsDataProvider.overrideWithValue(const []),
          lowStockAlertsProvider.overrideWith(MockEmptyLowStockNotifier.new),
          recentTransactionsProvider.overrideWithValue(const []),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _buildWrapper(
          container: container,
          child: SingleChildScrollView(
            child: Column(
              children: const [
                TopProductsChartCard(),
                LowStockAlertsCard(),
                RecentTransactionsTable(),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Sales Data Yet'), findsOneWidget);
      expect(find.text('Inventory Healthy'), findsOneWidget);
      expect(find.text('No Transactions in Selected Period'), findsOneWidget);
    });
  });

  group('Keyboard Usability & Accessibility Tests', () {
    testWidgets('KeyboardShortcutsDialog displays full POS keys reference', (tester) async {
      await tester.pumpWidget(
        _buildWrapper(
          child: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => KeyboardShortcutsDialog.show(ctx),
              child: const Text('Open Help'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Help'));
      await tester.pumpAndSettle();

      expect(find.text('POS Terminal Keyboard Shortcuts'), findsOneWidget);
      expect(find.text('F1'), findsOneWidget);
      expect(find.text('F2'), findsOneWidget);
      expect(find.text('F4'), findsOneWidget);
      expect(find.text('F8'), findsOneWidget);
      expect(find.text('F9'), findsOneWidget);

      await tester.tap(find.text('Got It'));
      await tester.pumpAndSettle();
      expect(find.text('POS Terminal Keyboard Shortcuts'), findsNothing);
    });

    testWidgets('LoginScreen responds to physical numeric keyboard events', (tester) async {
      await tester.pumpWidget(
        _buildWrapper(
          child: const LoginScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Send keyboard key events '0', '0', '0'
      await tester.sendKeyEvent(LogicalKeyboardKey.digit0);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.digit0);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.digit0);
      await tester.pumpAndSettle();

      // Backspace removes one digit
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();

      // Escape clears all digits
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
