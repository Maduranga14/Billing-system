import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../settings/providers/theme_provider.dart';
import '../providers/pos_providers.dart';

class PosHeader extends ConsumerStatefulWidget {
  final VoidCallback onOpenHoldTickets;
  final VoidCallback onOpenCustomer;

  const PosHeader({
    super.key,
    required this.onOpenHoldTickets,
    required this.onOpenCustomer,
  });

  @override
  ConsumerState<PosHeader> createState() => _PosHeaderState();
}

class _PosHeaderState extends ConsumerState<PosHeader> {
  late DateTime _currentTime;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isDark = theme.brightness == Brightness.dark;
    final heldTicketsAsync = ref.watch(holdTicketsProvider);
    final heldCount = heldTicketsAsync.value?.length ?? 0;
    final customer = ref.watch(selectedCustomerProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 950;
        final isVeryNarrow = constraints.maxWidth < 700;

        return Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? colors.charcoalDark : colors.charcoal,
            border: Border(
              bottom: BorderSide(color: colors.safetyOrange, width: 3),
            ),
          ),
          child: Row(
            children: [
              // Store Branding
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.safetyOrange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.handyman, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'PROBUILD HARDWARE',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  if (!isVeryNarrow)
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF4CAF50),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Terminal #01 • Cashier: Alex M.',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: const Color(0xFFB0BEC5),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const Spacer(),

              // Active Customer Badge Quick Access
              Flexible(
                child: InkWell(
                  onTap: widget.onOpenCustomer,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_outline, size: 18, color: colors.safetyOrange),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            customer.name,
                            style: theme.textTheme.labelMedium?.copyWith(color: Colors.white),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: colors.safetyOrange.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'F4',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.safetyOrange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Held Orders Button
              Badge(
                isLabelVisible: heldCount > 0,
                label: Text(
                  '$heldCount',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                backgroundColor: colors.warning,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  onPressed: widget.onOpenHoldTickets,
                  icon: const Icon(Icons.pause_circle_outline, size: 18),
                  label: Text(isVeryNarrow ? 'Held' : 'Held (F9)'),
                ),
              ),

              if (!isCompact) ...[
                const SizedBox(width: 10),
                // Live Clock
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, size: 16, color: Color(0xFF90A4AE)),
                      const SizedBox(width: 6),
                      Text(
                        Formatters.time(_currentTime),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(width: 10),

              // Widget Gallery Previewer Button
              IconButton(
                tooltip: 'Open Widget & Component Gallery',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  minimumSize: const Size(40, 40),
                ),
                icon: const Icon(
                  Icons.palette_outlined,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () => context.go('/gallery'),
              ),
              const SizedBox(width: 10),

              // Theme Toggle
              IconButton(
                tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  minimumSize: const Size(40, 40),
                ),
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () {
                  ref.read(themeModeProvider.notifier).toggleTheme();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
