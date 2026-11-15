import 'package:flutter/material.dart';
import '../../shell/widgets/placeholder_page.dart';
import '../../../shared/widgets/kpi_card.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(
      title: 'Inventory & Stock Management',
      subtitle: 'Real-time stock valuation, reorder thresholds, and bin locations',
      icon: Icons.inventory_2,
      primaryActionLabel: 'Stock Audit',
      kpis: [
        KpiCard(
          icon: Icons.warehouse,
          label: 'Total Stock Value',
          value: '\$248,390',
          trendPercent: 2.1,
          trendSubtitle: 'At weighted cost',
        ),
        KpiCard(
          icon: Icons.warning_amber_rounded,
          label: 'Low Stock Alerts',
          value: '18 Items',
          trendPercent: -5.0,
          trendSubtitle: 'Below minimum threshold',
        ),
        KpiCard(
          icon: Icons.error_outline,
          label: 'Out of Stock',
          value: '3 SKUs',
          trendSubtitle: 'PO pending delivery',
        ),
        KpiCard(
          icon: Icons.sync,
          label: 'Stock Turnover',
          value: '6.4x',
          trendPercent: 1.4,
          trendSubtitle: 'Annualized rate',
        ),
      ],
    );
  }
}
