import 'package:flutter/material.dart';
import '../../shell/widgets/placeholder_page.dart';
import '../../../shared/widgets/kpi_card.dart';

class PurchasingScreen extends StatelessWidget {
  const PurchasingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(
      title: 'Purchasing & Suppliers',
      subtitle: 'Supplier purchase orders, goods received notes (GRN), and reorders',
      icon: Icons.shopping_bag,
      primaryActionLabel: 'New Purchase Order',
      kpis: [
        KpiCard(
          icon: Icons.local_shipping_outlined,
          label: 'Open Purchase Orders',
          value: '14',
          trendSubtitle: 'Awaiting supplier dispatch',
        ),
        KpiCard(
          icon: Icons.factory_outlined,
          label: 'Active Vendors',
          value: '32',
          trendSubtitle: 'DeWalt, Stanley, Dulux...',
        ),
        KpiCard(
          icon: Icons.payments_outlined,
          label: 'Committed PO Value',
          value: '\$45,800',
          trendSubtitle: 'Payable on arrival',
        ),
        KpiCard(
          icon: Icons.assignment_turned_in_outlined,
          label: 'Fulfilled This Month',
          value: '42 POs',
          trendPercent: 8.2,
          trendSubtitle: 'Stock successfully checked in',
        ),
      ],
    );
  }
}
