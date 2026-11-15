import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../settings/providers/theme_provider.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/kpi_card.dart';
import '../../../shared/widgets/quantity_stepper.dart';
import '../../../shared/widgets/search_field.dart';
import '../../../shared/widgets/status_chip.dart';

class WidgetGalleryScreen extends ConsumerStatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  ConsumerState<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends ConsumerState<WidgetGalleryScreen> {
  final TextEditingController _searchController = TextEditingController();
  double _stepperValue = 5.0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Design System & Widget Gallery'),
        backgroundColor: isDark ? colors.charcoalDark : colors.charcoal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to Light Theme' : 'Switch to Dark Theme',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => ref.read(themeModeProvider.notifier).toggleTheme(),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: PrimaryButton(
              label: 'Open POS Screen',
              icon: Icons.point_of_sale,
              height: 44,
              onPressed: () => context.go('/'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Section 1: KPI Cards Grid
          _sectionTitle('KPI Metrics Cards', theme),
          Row(
            children: [
              const Expanded(
                child: KpiCard(
                  icon: Icons.attach_money,
                  label: "Today's Gross Sales",
                  value: '\$14,820.50',
                  trendPercent: 12.4,
                  trendSubtitle: 'vs. yesterday (\$13,180)',
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: KpiCard(
                  icon: Icons.receipt_long,
                  label: 'Completed Invoices',
                  value: '194',
                  trendPercent: 6.8,
                  trendSubtitle: 'Average ticket \$76.39',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  icon: Icons.warning_amber_rounded,
                  label: 'Low Stock Alerts',
                  value: '8 SKUs',
                  trendPercent: -4.2,
                  iconColor: colors.warning,
                  trendSubtitle: 'Requires reorder soon',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  icon: Icons.handyman,
                  label: 'Top Category',
                  value: 'Power Tools',
                  iconColor: colors.charcoal,
                  trendSubtitle: '42% of shift volume',
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Section 2: Buttons & Actions
          _sectionTitle('Primary & Secondary Buttons (56px Industrial Target)', theme),
          AppCard(
            child: Wrap(
              spacing: 16,
              runSpacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PrimaryButton(
                  label: 'Checkout Sale',
                  icon: Icons.payment,
                  shortcutBadge: 'F8',
                  onPressed: () {},
                ),
                PrimaryButton(
                  label: 'Add Line Item',
                  icon: Icons.add,
                  onPressed: () {},
                ),
                SecondaryButton(
                  label: 'Select Customer',
                  icon: Icons.person_search,
                  shortcutBadge: 'F4',
                  onPressed: () {},
                ),
                SecondaryButton(
                  label: 'Hold Transaction',
                  icon: Icons.pause,
                  shortcutBadge: 'F9',
                  onPressed: () {},
                ),
                const PrimaryButton(
                  label: 'Disabled Action',
                  onPressed: null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Section 3: Status Chips & Steppers
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Status Chips (Inventory States)', theme),
                    AppCard(
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          const StatusChip(status: StockStatus.inStock),
                          const StatusChip(status: StockStatus.lowStock),
                          const StatusChip(status: StockStatus.outOfStock),
                          StatusChip.fromQuantity(140),
                          StatusChip.fromQuantity(8),
                          StatusChip.fromQuantity(0),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Quantity Steppers (48px Touch Target)', theme),
                    AppCard(
                      child: Row(
                        children: [
                          QuantityStepper(
                            value: _stepperValue,
                            unit: 'box',
                            onChanged: (val) => setState(() => _stepperValue = val),
                          ),
                          const SizedBox(width: 24),
                          Text(
                            'Active Quantity: ${_stepperValue.toInt()} boxes',
                            style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Section 4: Search Bar with Barcode Shortcut
          _sectionTitle('Search Field with Barcode & Shortcut Badge', theme),
          AppCard(
            child: SearchField(
              controller: _searchController,
              shortcutKey: 'F2',
              hintText: 'Search hardware items by SKU, barcode, or name (e.g. "DeWalt", "M8 Bolts")...',
              onBarcodeTap: () {},
            ),
          ),
          const SizedBox(height: 32),

          // Section 5: Hourly Sales Mini-Chart (fl_chart)
          _sectionTitle('Sales Velocity Trend (fl_chart)', theme),
          AppCard(
            child: SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  barGroups: [
                    _buildBar(0, 12, colors),
                    _buildBar(1, 18, colors),
                    _buildBar(2, 28, colors),
                    _buildBar(3, 42, colors),
                    _buildBar(4, 34, colors),
                    _buildBar(5, 52, colors),
                    _buildBar(6, 46, colors),
                  ],
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, _) {
                          const hours = ['8 AM', '10 AM', '12 PM', '2 PM', '4 PM', '6 PM', '8 PM'];
                          if (val.toInt() < hours.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(hours[val.toInt()], style: theme.textTheme.labelSmall),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _buildBar(int x, double y, AppColorsExtension colors) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: colors.safetyOrange,
          width: 28,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
