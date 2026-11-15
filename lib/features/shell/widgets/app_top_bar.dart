import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_system/features/auth/providers/auth_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/keyboard_shortcuts_dialog.dart';
import '../../settings/providers/theme_provider.dart';

class AppTopBar extends ConsumerStatefulWidget implements PreferredSizeWidget {
  const AppTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64.0);

  @override
  ConsumerState<AppTopBar> createState() => _AppTopBarState();
}

class _AppTopBarState extends ConsumerState<AppTopBar> {
  late DateTime _currentTime;
  Timer? _clockTimer;
  final bool _isOnline = true;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _currentTime = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  void _triggerSync() {
    setState(() => _isSyncing = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() => _isSyncing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Offline transaction cache synchronized successfully.'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.cardBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Left: Shop Name & Register Tag
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'PROBUILD HARDWARE & TOOLS',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  fontSize: 17,
                ),
              ),
              Text(
                'Store #104 • Terminal 01',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.subtext,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),

          // Shift Status Chip ("Shift open" / "No shift")
          () {
            final shift = ref.watch(currentShiftProvider);
            final isOpen = shift != null && shift.isOpen;
            final chipColor = isOpen ? colors.success : colors.warning;

            return InkWell(
              onTap: () {
                if (isOpen) {
                  context.go('/close-shift');
                } else {
                  context.go('/open-shift');
                }
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: chipColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: chipColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: chipColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isOpen ? 'Shift open' : 'No shift',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: chipColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }(),
          const SizedBox(width: 14),

          // Live Date / Time
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.schedule, size: 16, color: colors.subtext),
                const SizedBox(width: 6),
                Text(
                  '${Formatters.date(_currentTime)} • ${Formatters.time(_currentTime)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),

          // Online / Offline Indicator (green/red dot)
          Tooltip(
            message: _isOnline ? 'Network status: Online' : 'Network status: Offline (Local Mode)',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _isOnline ? colors.success : colors.danger,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _isOnline ? 'Online' : 'Offline',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: _isOnline ? colors.success : colors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Sync Status Icon
          Tooltip(
            message: _isSyncing ? 'Synchronizing...' : 'Local DB Synced (Tap to force sync)',
            child: IconButton(
              icon: _isSyncing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.cloud_done_outlined, color: colors.subtext, size: 20),
              onPressed: _isSyncing ? null : _triggerSync,
            ),
          ),

          // Light / Dark Toggle
          Tooltip(
            message: isDark ? 'Switch to Light Theme' : 'Switch to Dark Theme',
            child: IconButton(
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                color: colors.subtext,
                size: 20,
              ),
              onPressed: () {
                ref.read(themeModeProvider.notifier).toggleTheme();
              },
            ),
          ),
          const SizedBox(width: 4),

          // Keyboard Shortcuts Help
          Tooltip(
            message: 'Keyboard Shortcuts (F1)',
            child: IconButton(
              icon: Icon(Icons.keyboard_outlined, color: colors.subtext, size: 20),
              onPressed: () => KeyboardShortcutsDialog.show(context),
            ),
          ),
          const SizedBox(width: 8),

          // Cashier Avatar with Name
          () {
            final currentUser = ref.watch(currentUserProvider);
            final initials = currentUser?.avatarInitials ?? 'AM';
            final name = currentUser?.name ?? 'Alex Miller';
            final roleLabel = currentUser?.role.label ?? 'Cashier';

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: colors.safetyOrange.withValues(alpha: 0.15),
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: colors.safetyOrange,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      roleLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.subtext,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            );
          }(),
        ],
      ),
    );
  }
}
