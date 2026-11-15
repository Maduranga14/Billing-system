import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/features/auth/providers/auth_providers.dart';
import 'package:pos_system/features/auth/widgets/cash_reconciliation_card.dart';
import 'package:pos_system/shared/widgets/app_card.dart';

class CloseShiftScreen extends ConsumerStatefulWidget {
  const CloseShiftScreen({super.key});

  @override
  ConsumerState<CloseShiftScreen> createState() => _CloseShiftScreenState();
}

class _CloseShiftScreenState extends ConsumerState<CloseShiftScreen> {
  late TextEditingController _countedCashController;
  final _closingNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final shift = ref.read(currentShiftProvider);
    final initialExpected = shift?.expectedCash ?? 685.50;
    _countedCashController = TextEditingController(text: initialExpected.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _countedCashController.dispose();
    _closingNotesController.dispose();
    super.dispose();
  }

  void _onConfirmCloseShift() {
    final counted = double.tryParse(_countedCashController.text.trim()) ?? 0.0;
    ref.read(currentShiftProvider.notifier).closeShift(
          countedCash: counted,
          notes: _closingNotesController.text.trim(),
        );

    // Logout and redirect to PIN login screen
    ref.read(currentUserProvider.notifier).logout();
    try {
      context.go('/login');
    } catch (_) {}

    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Shift successfully reconciled and closed. Terminal locked.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final shift = ref.watch(currentShiftProvider);

    // Fallback shift values if no shift was explicitly opened
    final floatAmount = shift?.startingCashFloat ?? 200.0;
    final cashSales = shift?.cashSales ?? 485.50;
    final expectedCash = floatAmount + cashSales;
    final cardSales = shift?.cardSales ?? 1240.0;
    final payNowSales = shift?.payNowSales ?? 312.40;
    final onAccountSales = shift?.onAccountSales ?? 620.00;
    final totalSales = cashSales + cardSales + payNowSales + onAccountSales;

    final countedCash = double.tryParse(_countedCashController.text.trim()) ?? expectedCash;
    final variance = countedCash - expectedCash;
    final hasVariance = variance.abs() > 0.009;

    return Scaffold(
      backgroundColor: colors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: AppCard(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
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
                              child: Icon(Icons.lock_clock_outlined, color: colors.primary, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Close Shift & Reconcile',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'Shift ${shift?.id ?? "SFT-104-01"} • Cashier: ${user?.name ?? "Alex Miller"}',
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
                      IconButton(
                        onPressed: () {
                          try {
                            context.go('/');
                          } catch (_) {}
                        },
                        icon: const Icon(Icons.close),
                        tooltip: 'Back to Register',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Divider(color: colors.borderLight),
                  const SizedBox(height: 16),

                  // Cash Drawer Reconciliation Card
                  CashReconciliationCard(
                    floatAmount: floatAmount,
                    cashSales: cashSales,
                    expectedCash: expectedCash,
                    countedCashController: _countedCashController,
                    onCountedChanged: (_) => setState(() {}),
                    variance: variance,
                    hasVariance: hasVariance,
                  ),
                  const SizedBox(height: 18),

                  // Electronic & Trade Sales Breakdown
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.inputBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ELECTRONIC & ON-ACCOUNT SALES',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.0),
                        ),
                        const SizedBox(height: 12),
                        _buildSummaryLine('Card Terminal Batches', '\$${cardSales.toStringAsFixed(2)}', colors),
                        const SizedBox(height: 6),
                        _buildSummaryLine('PayNow QR / Instant Pay', '\$${payNowSales.toStringAsFixed(2)}', colors),
                        const SizedBox(height: 6),
                        _buildSummaryLine('On Account (Trade Credit)', '\$${onAccountSales.toStringAsFixed(2)}', colors),
                        const SizedBox(height: 8),
                        Divider(color: colors.borderLight),
                        const SizedBox(height: 6),
                        _buildSummaryLine('Total Shift Revenue', '\$${totalSales.toStringAsFixed(2)}', colors, isBold: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Shift summary report sent to receipt printer.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        icon: const Icon(Icons.print_outlined, size: 18),
                        label: const Text('Print Statement'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          try {
                            context.go('/');
                          } catch (_) {}
                        },
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _onConfirmCloseShift,
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text(
                          'Confirm & Close Shift',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.danger,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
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

  Widget _buildSummaryLine(String label, String value, AppColorsExtension colors, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? colors.textPrimary : colors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
