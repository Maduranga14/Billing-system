import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/features/auth/providers/auth_providers.dart';
import 'package:pos_system/shared/widgets/app_card.dart';

class OpenShiftScreen extends ConsumerStatefulWidget {
  const OpenShiftScreen({super.key});

  @override
  ConsumerState<OpenShiftScreen> createState() => _OpenShiftScreenState();
}

class _OpenShiftScreenState extends ConsumerState<OpenShiftScreen> {
  final _floatController = TextEditingController(text: '200.00');
  final _notesController = TextEditingController();
  final _quickFloats = [50.0, 100.0, 150.0, 200.0, 250.0, 300.0];

  @override
  void dispose() {
    _floatController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onOpenShift() {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      context.go('/login');
      return;
    }

    final floatVal = double.tryParse(_floatController.text.trim()) ?? 200.0;
    ref.read(currentShiftProvider.notifier).openShift(
          user: user,
          startingCashFloat: floatVal,
          notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
        );

    try {
      context.go('/');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final now = DateTime.now();

    return Scaffold(
      backgroundColor: colors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: AppCard(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with Register Tag & Staff Info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.point_of_sale, color: colors.primary, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Open Register Shift',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'Terminal #01 • ${DateFormat('EEE, MMM d, yyyy').format(now)}',
                                    style: TextStyle(color: colors.textSecondary, fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Cashier Badge
                      if (user != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: colors.inputBackground,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: colors.borderLight),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: colors.primary,
                                child: Text(
                                  user.avatarInitials,
                                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                user.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Divider(color: colors.borderLight),
                  const SizedBox(height: 20),

                  // Prompt text
                  Text(
                    'Opening Cash Drawer Float',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Count the physical cash in the drawer and record the starting base float. This value is used to calculate cash variance at shift closing.',
                    style: TextStyle(color: colors.textSecondary, fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 18),

                  // Amount Input Field
                  TextField(
                    controller: _floatController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                      letterSpacing: 1.0,
                    ),
                    decoration: InputDecoration(
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 16, right: 8),
                        child: Text(
                          '\$',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: colors.primary),
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                      filled: true,
                      fillColor: colors.inputBackground,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: colors.borderLight),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: colors.primary, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Quick Float Selection Chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final val in _quickFloats)
                        ActionChip(
                          label: Text('\$${val.toStringAsFixed(0)}'),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _floatController.text == val.toStringAsFixed(2)
                                ? colors.primary
                                : colors.textPrimary,
                          ),
                          backgroundColor: _floatController.text == val.toStringAsFixed(2)
                              ? colors.primary.withValues(alpha: 0.12)
                              : colors.inputBackground,
                          side: BorderSide(
                            color: _floatController.text == val.toStringAsFixed(2)
                                ? colors.primary
                                : colors.borderLight,
                          ),
                          onPressed: () {
                            setState(() {
                              _floatController.text = val.toStringAsFixed(2);
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Shift Notes
                  TextField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: 'Opening Notes (Optional)',
                      hintText: 'e.g. Verified by Store Manager, Till 01 reset',
                      filled: true,
                      fillColor: colors.inputBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: colors.borderLight),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Action Buttons
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          ref.read(currentUserProvider.notifier).logout();
                          context.go('/login');
                        },
                        icon: const Icon(Icons.arrow_back, size: 16),
                        label: const Text('Switch User'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _onOpenShift,
                          icon: const Icon(Icons.login, size: 18),
                          label: const Text(
                            'Open Shift & Enter POS',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
