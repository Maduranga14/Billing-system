import 'package:flutter/material.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/models/customer.dart';

class CustomerDetailHeader extends StatelessWidget {
  final Customer customer;
  final VoidCallback onReceivePayment;
  final VoidCallback onPrintStatement;
  final VoidCallback onNewQuotation;

  const CustomerDetailHeader({
    super.key,
    required this.customer,
    required this.onReceivePayment,
    required this.onPrintStatement,
    required this.onNewQuotation,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        border: Border(bottom: BorderSide(color: colors.borderLight)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Initials Avatar
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: customer.isContractor ? colors.charcoal : colors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              customer.initials,
              style: TextStyle(
                color: customer.isContractor ? Colors.white : colors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Name, Company, Phone, Price Tier Badge
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        customer.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Price Tier Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: customer.isContractor
                            ? colors.primary.withValues(alpha: 0.12)
                            : colors.inputBackground,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: customer.isContractor ? colors.primary : colors.borderLight,
                        ),
                      ),
                      child: Text(
                        customer.priceTier.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: customer.isContractor ? colors.primary : colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Company, Phone, Email
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    if (customer.company.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.business_outlined, size: 16, color: colors.textSecondary),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 160),
                            child: Text(
                              customer.company,
                              style: TextStyle(color: colors.textSecondary, fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.phone_outlined, size: 16, color: colors.textSecondary),
                        const SizedBox(width: 4),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 130),
                          child: Text(
                            customer.phone,
                            style: TextStyle(color: colors.textSecondary, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (customer.email != 'N/A')
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.email_outlined, size: 16, color: colors.textSecondary),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 180),
                            child: Text(
                              customer.email,
                              style: TextStyle(color: colors.textSecondary, fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Actions Row
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: onPrintStatement,
                icon: const Icon(Icons.print_outlined, size: 18),
                label: const Text('Print Statement'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              OutlinedButton.icon(
                onPressed: onNewQuotation,
                icon: const Icon(Icons.request_quote_outlined, size: 18),
                label: const Text('New Quotation'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              ElevatedButton.icon(
                onPressed: onReceivePayment,
                icon: const Icon(Icons.payments_outlined, size: 18, color: Colors.white),
                label: const Text(
                  'Receive Payment',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
