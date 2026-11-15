import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/models/customer.dart';
import 'customer_credit_card.dart';
import 'customer_detail_header.dart';
import 'receive_payment_dialog.dart';
import 'tabs/customer_ledger_tab.dart';
import 'tabs/customer_payments_tab.dart';
import 'tabs/customer_purchases_tab.dart';
import 'tabs/customer_quotations_tab.dart';

class CustomerDetailPane extends ConsumerStatefulWidget {
  final Customer? customer;

  const CustomerDetailPane({super.key, required this.customer});

  @override
  ConsumerState<CustomerDetailPane> createState() => _CustomerDetailPaneState();
}

class _CustomerDetailPaneState extends ConsumerState<CustomerDetailPane>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  void disposeValidate() {
    _tabController.dispose();
  }

  @override
  void dispose() {
    disposeValidate();
    super.dispose();
  }

  void _handleReceivePayment(Customer customer) {
    ReceivePaymentDialog.show(context, customer);
  }

  void _handlePrintStatement(Customer customer) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Generating official statement of account for ${customer.name}...'),
        backgroundColor: context.appColors.primary,
      ),
    );
  }

  void _handleNewQuotation(Customer customer) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Starting new quotation for ${customer.name} (Price Tier: ${customer.priceTier.label})'),
        backgroundColor: context.appColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final customer = widget.customer;

    if (customer == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_outline, size: 64, color: colors.textSecondary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              'Select a customer to view account details',
              style: theme.textTheme.titleMedium?.copyWith(color: colors.textPrimary, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    return Container(
      color: colors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with actions
          CustomerDetailHeader(
            customer: customer,
            onReceivePayment: () => _handleReceivePayment(customer),
            onPrintStatement: () => _handlePrintStatement(customer),
            onNewQuotation: () => _handleNewQuotation(customer),
          ),

          // Credit Card with progress bar & overdue metrics
          CustomerCreditCard(customer: customer),

          // Tabs Header
          Container(
            color: colors.cardBackground,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: colors.primary,
              labelColor: colors.primary,
              unselectedLabelColor: colors.textSecondary,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              tabs: const [
                Tab(text: 'Purchase History'),
                Tab(text: 'Ledger / Statement'),
                Tab(text: 'Quotations'),
                Tab(text: 'Payments Received'),
              ],
            ),
          ),

          // Tabs Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                CustomerPurchasesTab(customer: customer),
                CustomerLedgerTab(customer: customer),
                CustomerQuotationsTab(customer: customer),
                CustomerPaymentsTab(customer: customer),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
