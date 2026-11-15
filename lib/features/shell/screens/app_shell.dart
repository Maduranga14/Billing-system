import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/app_nav_rail.dart';
import '../widgets/app_top_bar.dart';

class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();

    return Scaffold(
      body: Row(
        children: [
          // Persistent Left Navigation Rail (~96px)
          AppNavRail(currentRoute: location),

          // Main Content Area with Persistent Top Bar (64px)
          Expanded(
            child: Column(
              children: [
                const AppTopBar(),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
