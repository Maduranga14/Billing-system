import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/features/reports/providers/dashboard_providers.dart';
import 'package:pos_system/shared/widgets/app_card.dart';
import 'create_po_dialog.dart';

class LowStockAlertsCard extends ConsumerWidget {
  const LowStockAlertsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final alerts = ref.watch(lowStockAlertsProvider);
    final criticalCount = alerts.where((a) => a.isCritical).length;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: colors.danger, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Low-Stock Alerts',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.danger.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$criticalCount Critical',
                  style: TextStyle(
                    color: colors.danger,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // List of items or empty state
          if (alerts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline, size: 48, color: colors.success),
                    const SizedBox(height: 12),
                    Text('Inventory Healthy', style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text('All hardware products are above reorder thresholds.', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: alerts.length,
              separatorBuilder: (_, _) => Divider(height: 16, color: colors.borderLight),
              itemBuilder: (context, index) {
                final item = alerts[index];
                final isCritical = item.isCritical;
                final statusColor = isCritical ? colors.danger : colors.warning;

                return Row(
                  children: [
                    // Department / Status indicator
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        isCritical ? Icons.error_outline : Icons.warning_amber_outlined,
                        color: statusColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Product Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: colors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                'SKU: ${item.sku}',
                                style: TextStyle(color: colors.textSecondary, fontSize: 11, fontFamily: 'monospace'),
                              ),
                              const SizedBox(width: 8),
                              Text('•', style: TextStyle(color: colors.textSecondary, fontSize: 10)),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  item.category,
                                  style: TextStyle(color: colors.textSecondary, fontSize: 11),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Stock Level indicator
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${item.currentStock}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: statusColor,
                              ),
                            ),
                            Text(
                              ' / ${item.minStock} min',
                              style: TextStyle(color: colors.textSecondary, fontSize: 11),
                            ),
                          ],
                        ),
                        Text(
                          'Reorder: ${item.reorderQuantity}',
                          style: TextStyle(color: colors.textSecondary, fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),

                    // Create PO Button
                    ElevatedButton.icon(
                      onPressed: () => CreatePoDialog.show(context, ref, item),
                      icon: const Icon(Icons.add_shopping_cart, size: 14),
                      label: const Text('Create PO'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        minimumSize: const Size(0, 32),
                        textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        elevation: 0,
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
