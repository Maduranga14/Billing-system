import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_shortcuts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_search_field.dart';
import '../../../shared/widgets/keyboard_shortcuts_dialog.dart';
import '../providers/pos_providers.dart';
import '../../../data/repositories/repository_providers.dart';
import '../widgets/barcode_scanner_listener.dart';
import '../widgets/cart_panel.dart';
import '../widgets/category_selector.dart';
import '../widgets/customer_modal.dart';
import '../widgets/hold_tickets_modal.dart';
import '../widgets/payment_modal.dart';
import '../widgets/product_grid.dart';
import '../widgets/product_variant_modal.dart';

class PosScreen extends ConsumerStatefulWidget {
  const PosScreen({super.key});

  @override
  ConsumerState<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends ConsumerState<PosScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _focusSearch() {
    _searchFocusNode.requestFocus();
    _searchController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _searchController.text.length,
    );
  }

  Future<void> _handleProductSubmitted(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final repo = ref.read(productRepositoryProvider);
    final match = await repo.getProductByBarcode(trimmed);
    final product = match ?? (await repo.searchProducts(trimmed)).firstOrNull;
    if (!mounted || product == null) return;

    if (product.hasMultipleVariantsOrUnits) {
      await ProductVariantModal.show(context, product);
    } else {
      final customer = ref.read(selectedCustomerProvider);
      ref.read(cartProvider.notifier).addProduct(product, customer: customer);
    }
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).setQuery('');
  }

  void _openCustomerModal() {
    showDialog(
      context: context,
      builder: (_) => const CustomerModal(),
    );
  }

  void _openPaymentModal() {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;

    showDialog(
      context: context,
      builder: (_) => const PaymentModal(),
    );
  }

  void _openHoldTicketsModal() {
    showDialog(
      context: context,
      builder: (_) => const HoldTicketsModal(),
    );
  }

  Future<void> _handleHoldCurrentCart() async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;

    final noteController = TextEditingController();
    final shouldHold = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final colors = ctx.appColors;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Hold Current Sale (F9)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Park this cart so you can serve another customer in line:'),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Optional note (e.g. "Customer getting more paint")',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: colors.warning),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Hold Sale'),
            ),
          ],
        );
      },
    );

    if (shouldHold == true && mounted) {
      await ref.read(holdTicketsProvider.notifier).holdCart(noteController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cart held. Press F9 or top Held badge to recall.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final heldTicketsAsync = ref.watch(holdTicketsProvider);
    final heldCount = heldTicketsAsync.value?.length ?? 0;

    return Shortcuts(
      shortcuts: AppShortcuts.shortcuts,
      child: Actions(
        actions: {
          HelpIntent: CallbackAction<HelpIntent>(
            onInvoke: (_) => KeyboardShortcutsDialog.show(context),
          ),
          SearchIntent: CallbackAction<SearchIntent>(
            onInvoke: (_) => _focusSearch(),
          ),
          CustomerIntent: CallbackAction<CustomerIntent>(
            onInvoke: (_) => _openCustomerModal(),
          ),
          PayIntent: CallbackAction<PayIntent>(
            onInvoke: (_) => _openPaymentModal(),
          ),
          HoldIntent: CallbackAction<HoldIntent>(
            onInvoke: (_) => _handleHoldCurrentCart(),
          ),
        },
        child: Focus(
          autofocus: true,
          child: BarcodeScannerListener(
            child: Scaffold(
              body: LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth >= 900;

                  final catalogSection = Column(
                    children: [
                      // Search Bar & Held Orders Toolbar
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: AppSearchField(
                                controller: _searchController,
                                focusNode: _searchFocusNode,
                                onChanged: (query) {
                                  ref.read(searchQueryProvider.notifier).setQuery(query);
                                },
                                onClear: () {
                                  ref.read(searchQueryProvider.notifier).setQuery('');
                                },
                                onSubmitted: _handleProductSubmitted,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Badge(
                              isLabelVisible: heldCount > 0,
                              label: Text(
                                '$heldCount',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              backgroundColor: colors.warning,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: theme.colorScheme.onSurface,
                                  side: BorderSide(color: colors.cardBorder, width: 1.5),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _openHoldTicketsModal,
                                icon: Icon(Icons.pause_circle_outline, color: colors.warning, size: 20),
                                label: const Text('Held (F9)'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Category Selector
                      const CategorySelector(),
                      const SizedBox(height: 8),
                      // Product Grid
                      const Expanded(child: ProductGrid()),
                    ],
                  );

                  if (isDesktop) {
                    return Row(
                      children: [
                        Expanded(child: catalogSection),
                        SizedBox(
                          width: 440,
                          child: CartPanel(
                            onOpenCustomerModal: _openCustomerModal,
                            onOpenPaymentModal: _openPaymentModal,
                            onHoldCart: _handleHoldCurrentCart,
                          ),
                        ),
                      ],
                    );
                  }

                  // Tablet / Compact side-by-side layout:
                  return Row(
                    children: [
                      Expanded(flex: 5, child: catalogSection),
                      Expanded(
                        flex: 4,
                        child: CartPanel(
                          onOpenCustomerModal: _openCustomerModal,
                          onOpenPaymentModal: _openPaymentModal,
                          onHoldCart: _handleHoldCurrentCart,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
