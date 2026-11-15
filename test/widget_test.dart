import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/data/mock/mock_users.dart';
import 'package:pos_system/features/auth/providers/auth_providers.dart';
import 'package:pos_system/features/gallery/screens/widget_gallery_screen.dart';
import 'package:pos_system/main.dart';
import 'package:pos_system/models/app_user.dart';
import 'package:pos_system/models/shift.dart';

class _TestCurrentUserNotifier extends CurrentUserNotifier {
  @override
  AppUser? build() => mockUsers[1];
}

class _TestCurrentShiftNotifier extends CurrentShiftNotifier {
  @override
  Shift? build() => Shift(
        id: 'SFT-001',
        userId: mockUsers[1].id,
        userName: mockUsers[1].name,
        userRole: mockUsers[1].role,
        startTime: DateTime.now(),
        startingCashFloat: 200.0,
        isOpen: true,
      );
}

void main() {
  testWidgets('App shell and POS screen smoke test on 1920x1080 desktop', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith(_TestCurrentUserNotifier.new),
          currentShiftProvider.overrideWith(_TestCurrentShiftNotifier.new),
        ],
        child: const HardwarePosApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify persistent top bar
    expect(find.text('PROBUILD HARDWARE & TOOLS'), findsOneWidget);
    expect(find.text('Shift open'), findsOneWidget);
    expect(find.text('Sarah Connor'), findsOneWidget);

    // Verify left navigation rail items
    expect(find.text('Sales'), findsOneWidget);
    expect(find.text('Products'), findsOneWidget);
    expect(find.text('Inventory'), findsOneWidget);
    expect(find.text('Customers'), findsOneWidget);
    expect(find.text('Quotations'), findsOneWidget);
    expect(find.text('Purchasing'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // Verify main sales view
    expect(find.text('CHECKOUT'), findsOneWidget);
  });

  testWidgets('Widget gallery screen renders all design components', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: WidgetGalleryScreen(),
        ),
      ),
    );

    expect(find.text('Design System & Widget Gallery'), findsOneWidget);
    expect(find.text('Checkout Sale'), findsOneWidget);
  });
}
