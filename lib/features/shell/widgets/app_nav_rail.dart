import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_system/features/auth/providers/auth_providers.dart';
import 'package:pos_system/models/app_user.dart';
import '../../../core/theme/app_colors.dart';

class NavItemData {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;

  const NavItemData({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
  });
}

class AppNavRail extends ConsumerWidget {
  final String currentRoute;

  const AppNavRail({
    super.key,
    required this.currentRoute,
  });

  static const List<NavItemData> navItems = [
    NavItemData(
      label: 'Sales',
      icon: Icons.point_of_sale_outlined,
      activeIcon: Icons.point_of_sale,
      route: '/',
    ),
    NavItemData(
      label: 'Products',
      icon: Icons.category_outlined,
      activeIcon: Icons.category,
      route: '/products',
    ),
    NavItemData(
      label: 'Inventory',
      icon: Icons.inventory_2_outlined,
      activeIcon: Icons.inventory_2,
      route: '/inventory',
    ),
    NavItemData(
      label: 'Customers',
      icon: Icons.people_outline,
      activeIcon: Icons.people,
      route: '/customers',
    ),
    NavItemData(
      label: 'Quotations',
      icon: Icons.request_quote_outlined,
      activeIcon: Icons.request_quote,
      route: '/quotations',
    ),
    NavItemData(
      label: 'Purchasing',
      icon: Icons.shopping_bag_outlined,
      activeIcon: Icons.shopping_bag,
      route: '/purchasing',
    ),
    NavItemData(
      label: 'Reports',
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart,
      route: '/reports',
    ),
    NavItemData(
      label: 'Settings',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings,
      route: '/settings',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentUser = ref.watch(currentUserProvider);
    final isCashier = currentUser?.role == UserRole.cashier;

    final visibleNavItems = navItems.where((item) {
      if (isCashier && (item.route == '/reports' || item.route == '/settings')) {
        return false;
      }
      return true;
    }).toList();

    return Container(
      width: 96,
      decoration: BoxDecoration(
        color: isDark ? colors.charcoalDark : colors.charcoal,
        border: Border(
          right: BorderSide(
            color: colors.cardBorder.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          // Shop Logo
          InkWell(
            onTap: () => context.go('/'),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: colors.safetyOrange,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: colors.safetyOrange.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.handyman, color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'PROBUILD',
            style: theme.textTheme.labelSmall?.copyWith(
              color: Colors.white70,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 14),
          Divider(
            color: Colors.white.withValues(alpha: 0.1),
            height: 1,
            indent: 14,
            endIndent: 14,
          ),
          const SizedBox(height: 8),

          // Nav Items Scrollable Rail
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              itemCount: visibleNavItems.length,
              separatorBuilder: (_, _) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                final item = visibleNavItems[index];
                final isSelected = currentRoute == item.route ||
                    (item.route != '/' && currentRoute.startsWith(item.route));

                return _buildRailItem(context, item, isSelected, colors, theme);
              },
            ),
          ),

          // Bottom: Logged-in User Avatar & Logout Button
          Divider(
            color: Colors.white.withValues(alpha: 0.1),
            height: 1,
            indent: 14,
            endIndent: 14,
          ),
          const SizedBox(height: 8),
          Tooltip(
            message: currentUser != null
                ? '${currentUser.name} (${currentUser.role.label})'
                : 'Cashier: Alex Miller',
            child: CircleAvatar(
              radius: 18,
              backgroundColor: colors.surfaceVariant,
              child: Text(
                currentUser?.avatarInitials ?? 'AM',
                style: TextStyle(
                  color: colors.charcoal,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          IconButton(
            tooltip: 'End Shift / Logout',
            icon: const Icon(Icons.logout, color: Colors.white70, size: 20),
            onPressed: () => _showLogoutDialog(context, ref),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildRailItem(
    BuildContext context,
    NavItemData item,
    bool isSelected,
    AppColorsExtension colors,
    ThemeData theme,
  ) {
    return Material(
      color: isSelected ? colors.safetyOrange : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => context.go(item.route),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? item.activeIcon : item.icon,
                color: isSelected ? Colors.white : Colors.white70,
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                item.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) {
        final colors = ctx.appColors;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Shift & User Session'),
          content: const Text(
            'Would you like to close the active register shift with cash reconciliation, or quickly lock/log out?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            OutlinedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                ref.read(currentUserProvider.notifier).logout();
                context.go('/login');
              },
              child: const Text('Lock / Switch User'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: colors.danger),
              onPressed: () {
                Navigator.of(ctx).pop();
                context.go('/close-shift');
              },
              child: const Text('Close Shift', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
