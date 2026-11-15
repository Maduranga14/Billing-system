import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_system/features/auth/providers/auth_providers.dart';
import 'package:pos_system/features/auth/screens/close_shift_screen.dart';
import 'package:pos_system/features/auth/screens/login_screen.dart';
import 'package:pos_system/features/auth/screens/open_shift_screen.dart';
import 'package:pos_system/models/app_user.dart';
import '../features/customers/screens/customers_screen.dart';
import '../features/gallery/screens/widget_gallery_screen.dart';
import '../features/inventory/screens/inventory_screen.dart';
import '../features/pos/screens/pos_screen.dart';
import '../features/products/screens/products_screen.dart';
import '../features/purchasing/screens/purchasing_screen.dart';
import '../features/quotations/screens/quotations_screen.dart';
import '../features/reports/screens/reports_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/shell/screens/app_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  redirect: (BuildContext context, GoRouterState state) {
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      final currentUser = container.read(currentUserProvider);
      final shift = container.read(currentShiftProvider);
      final loc = state.matchedLocation;

      // 1. Not logged in -> must be on /login
      if (currentUser == null) {
        return loc == '/login' ? null : '/login';
      }

      // 2. Logged in and on /login -> route to /open-shift or /
      if (loc == '/login') {
        return (shift == null || !shift.isOpen) ? '/open-shift' : '/';
      }

      // 3. Logged in, but shift is not open -> allow /open-shift or redirect to it
      if (shift == null || !shift.isOpen) {
        return (loc == '/open-shift') ? null : '/open-shift';
      }

      // 4. Close shift screen is allowed for logged-in users with an open shift
      if (loc == '/close-shift') {
        return null;
      }

      // 5. Role Guard: Cashiers cannot access /reports or /settings
      if (currentUser.role == UserRole.cashier) {
        if (loc == '/reports' || loc == '/settings') {
          return '/';
        }
      }
    } catch (_) {
      // In isolated environments without ProviderScope, do not block
    }
    return null;
  },
  routes: [
    // Standalone Auth & Shift routes
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/open-shift',
      builder: (context, state) => const OpenShiftScreen(),
    ),
    GoRoute(
      path: '/close-shift',
      builder: (context, state) => const CloseShiftScreen(),
    ),

    // Authenticated Shell routes
    ShellRoute(
      builder: (context, state, child) {
        return AppShell(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const PosScreen(),
        ),
        GoRoute(
          path: '/products',
          builder: (context, state) => const ProductsScreen(),
        ),
        GoRoute(
          path: '/inventory',
          builder: (context, state) => const InventoryScreen(),
        ),
        GoRoute(
          path: '/customers',
          builder: (context, state) => const CustomersScreen(),
        ),
        GoRoute(
          path: '/quotations',
          builder: (context, state) => const QuotationsScreen(),
        ),
        GoRoute(
          path: '/purchasing',
          builder: (context, state) => const PurchasingScreen(),
        ),
        GoRoute(
          path: '/reports',
          builder: (context, state) => const ReportsScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/gallery',
          builder: (context, state) => const WidgetGalleryScreen(),
        ),
      ],
    ),
  ],
);
