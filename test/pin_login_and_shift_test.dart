import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/app_theme.dart';
import 'package:pos_system/data/mock/mock_users.dart';
import 'package:pos_system/features/auth/providers/auth_providers.dart';
import 'package:pos_system/features/auth/screens/close_shift_screen.dart';
import 'package:pos_system/features/auth/screens/login_screen.dart';
import 'package:pos_system/features/auth/screens/open_shift_screen.dart';
import 'package:pos_system/features/shell/widgets/app_nav_rail.dart';

void main() {
  testWidgets('LoginScreen renders split layout, staff avatars, and keypad', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Left branding
    expect(find.text('PROBUILD'), findsOneWidget);
    expect(find.text('HARDWARE & INDUSTRIAL POS'), findsOneWidget);
    expect(find.text('Fast, Reliable\nCheckout Terminal'), findsOneWidget);

    // Verify Right staff avatars
    expect(find.text('Select Staff Member'), findsOneWidget);
    expect(find.text('Alex Miller'), findsOneWidget);
    expect(find.text('Sarah Connor'), findsOneWidget);
    expect(find.text('Marcus Vance'), findsOneWidget);

    // Verify keypad buttons
    expect(find.text('1'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
  });

  testWidgets('Incorrect PIN shows error message; correct PIN logs in', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Select Manager Sarah Connor (PIN is 1234)
    await tester.tap(find.text('Sarah Connor'));
    await tester.pumpAndSettle();
    expect(find.text('PIN for Sarah Connor'), findsOneWidget);

    // Enter wrong PIN: 9, 9, 9, 9
    await tester.tap(find.text('9'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9'));
    await tester.pumpAndSettle();

    // Error message displayed
    expect(find.textContaining('Invalid PIN for Sarah Connor'), findsOneWidget);
    expect(container.read(currentUserProvider), isNull);

    // Enter correct PIN: 1, 2, 3, 4
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('4'));
    await tester.pumpAndSettle();

    // User is now logged in as Sarah Connor (Manager)
    expect(container.read(currentUserProvider)?.name, 'Sarah Connor');
    expect(container.read(currentUserProvider)?.isManager, isTrue);
  });

  testWidgets('OpenShiftScreen allows setting cash float and opens shift', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(currentUserProvider.notifier).setUser(mockUsers[0]); // Alex Miller

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OpenShiftScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Open Register Shift'), findsOneWidget);
    expect(find.text('Opening Cash Drawer Float'), findsOneWidget);
    expect(find.text('200.00'), findsOneWidget);

    // Tap quick chip $250
    await tester.tap(find.text('\$250'));
    await tester.pumpAndSettle();
    expect(find.text('250.00'), findsOneWidget);

    // Tap Open Shift button
    await tester.tap(find.text('Open Shift & Enter POS'));
    await tester.pumpAndSettle();

    // Verify shift is open in provider
    final shift = container.read(currentShiftProvider);
    expect(shift, isNotNull);
    expect(shift?.isOpen, isTrue);
    expect(shift?.startingCashFloat, 250.0);
  });

  testWidgets('CloseShiftScreen displays reconciliation, variance, and non-cash totals', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(currentUserProvider.notifier).setUser(mockUsers[0]);
    container.read(currentShiftProvider.notifier).openShift(
          user: mockUsers[0],
          startingCashFloat: 200.0,
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const CloseShiftScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Header and Titles
    expect(find.text('Close Shift & Reconcile'), findsOneWidget);
    expect(find.text('CASH DRAWER RECONCILIATION'), findsOneWidget);
    expect(find.text('ELECTRONIC & ON-ACCOUNT SALES'), findsOneWidget);

    // Verify Expected Cash: Starting Float ($200) + Cash Sales ($485.50) = $685.50
    expect(find.text('\$685.50'), findsWidgets);

    // Verify Card and PayNow Totals
    expect(find.text('\$1240.00'), findsOneWidget);
    expect(find.text('\$312.40'), findsOneWidget);

    // Initially balanced ($0.00 variance)
    expect(find.text('Cash Drawer Balanced'), findsOneWidget);

    // Enter physical count with shortage ($670.00 -> -$15.50 shortage)
    final countedField = find.byType(TextField).first;
    await tester.enterText(countedField, '670.00');
    await tester.pumpAndSettle();

    // Red shortage banner
    expect(find.text('Cash Shortage'), findsOneWidget);
    expect(find.text('-\$15.50'), findsOneWidget);
  });

  testWidgets('AppNavRail hides Reports and Settings from Cashiers but shows them for Managers', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    // 1. Set Cashier (Alex Miller)
    container.read(currentUserProvider.notifier).setUser(mockUsers[0]);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: AppNavRail(currentRoute: '/')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Cashier sees Sales, Products, Inventory, Customers
    expect(find.text('Sales'), findsOneWidget);
    expect(find.text('Products'), findsOneWidget);
    expect(find.text('Customers'), findsOneWidget);

    // Reports and Settings are HIDDEN from Cashier
    expect(find.text('Reports'), findsNothing);
    expect(find.text('Settings'), findsNothing);

    // 2. Switch to Manager (Sarah Connor)
    container.read(currentUserProvider.notifier).setUser(mockUsers[1]);
    await tester.pumpAndSettle();

    // Manager SEES Reports and Settings
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
