import 'package:flutter/material.dart';
import '../../shell/widgets/placeholder_page.dart';
import '../../../shared/widgets/kpi_card.dart';

class QuotationsScreen extends StatelessWidget {
  const QuotationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(
      title: 'Quotations & Proformas',
      subtitle: 'Prepare building contractor estimates, price locks, and tender bids',
      icon: Icons.request_quote,
      primaryActionLabel: 'Create Quote',
      kpis: [
        KpiCard(
          icon: Icons.pending_actions,
          label: 'Pending Quotes',
          value: '29',
          trendPercent: 12.0,
          trendSubtitle: 'Awaiting customer approval',
        ),
        KpiCard(
          icon: Icons.monetization_on_outlined,
          label: 'Pipeline Value',
          value: '\$112,450',
          trendSubtitle: 'Open estimates value',
        ),
        KpiCard(
          icon: Icons.check_circle_outline,
          label: 'Conversion Rate',
          value: '68.5%',
          trendPercent: 3.4,
          trendSubtitle: 'Quotes turned to sales',
        ),
        KpiCard(
          icon: Icons.timelapse,
          label: 'Avg. Validity',
          value: '14 Days',
          trendSubtitle: 'Price guarantee period',
        ),
      ],
    );
  }
}
