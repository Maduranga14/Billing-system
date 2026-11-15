import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_card.dart';
import '../../settings/providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.safetyOrange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.settings, color: colors.safetyOrange, size: 28),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'System & Store Settings',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Configure peripherals, cash drawers, receipt printers, and register defaults',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.subtext,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Settings Cards
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Display & Ergonomics', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Theme Mode'),
                  subtitle: Text(themeMode == ThemeMode.dark ? 'Currently Dark Theme' : 'Currently Light Theme'),
                  trailing: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Light')),
                      ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Dark')),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (set) => ref.read(themeModeProvider.notifier).setTheme(set.first),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hardware Peripherals (Desktop Windows)', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.print_outlined),
                  title: const Text('Thermal Receipt Printer'),
                  subtitle: const Text('Epson TM-T88VI (USB • COM3)'),
                  trailing: Chip(label: const Text('Connected'), backgroundColor: colors.success.withValues(alpha: 0.15)),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.qr_code_scanner),
                  title: const Text('Barcode Wedge Scanner'),
                  subtitle: const Text('Honeywell Voyager 1400g (USB HID Keyboard)'),
                  trailing: Chip(label: const Text('Active'), backgroundColor: colors.success.withValues(alpha: 0.15)),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.point_of_sale_outlined),
                  title: const Text('Electronic Cash Drawer'),
                  subtitle: const Text('RJ12 Trigger via Printer (Pulse 100ms)'),
                  trailing: Chip(label: const Text('Ready'), backgroundColor: colors.success.withValues(alpha: 0.15)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
