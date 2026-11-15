import 'package:flutter/material.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';

class SerialWarrantyTab extends StatelessWidget {
  final bool hasSerialTracking;
  final ValueChanged<bool> onSerialTrackingChanged;
  final int warrantyMonths;
  final ValueChanged<int> onWarrantyMonthsChanged;
  final TextEditingController warrantyTermsController;

  const SerialWarrantyTab({
    super.key,
    required this.hasSerialTracking,
    required this.onSerialTrackingChanged,
    required this.warrantyMonths,
    required this.onWarrantyMonthsChanged,
    required this.warrantyTermsController,
  });

  static const List<int> warrantyOptions = [0, 3, 6, 12, 24, 36, 60];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Serial Number Tracking & Warranty',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),

          // Serial Tracking Switch Tile
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.cardBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: hasSerialTracking ? colors.primary.withValues(alpha: 0.5) : colors.borderLight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.qr_code_scanner, color: colors.primary, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Individual Serial Number Tracking',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Requires scanning or recording individual serial numbers on invoices for warranties and audits.',
                        style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: hasSerialTracking,
                  activeThumbColor: colors.primary,
                  onChanged: onSerialTrackingChanged,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Warranty Duration Dropdown
          DropdownButtonFormField<int>(
            initialValue: warrantyOptions.contains(warrantyMonths) ? warrantyMonths : 12,
            decoration: InputDecoration(
              labelText: 'Warranty Period *',
              prefixIcon: Icon(Icons.verified_user_outlined, color: colors.primary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            items: warrantyOptions.map((months) {
              final label = months == 0 ? 'No Warranty' : '$months Months';
              return DropdownMenuItem(value: months, child: Text(label));
            }).toList(),
            onChanged: (val) {
              if (val != null) onWarrantyMonthsChanged(val);
            },
          ),
          const SizedBox(height: 18),

          // Warranty Terms & Conditions
          TextFormField(
            controller: warrantyTermsController,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Warranty Coverage Terms',
              hintText: 'e.g. 1-to-1 manufacturer replacement against motor or battery defects within 1 year.',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 20),

          // Policy notice box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.inputBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colors.borderLight),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, color: colors.textSecondary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Warranty details are printed automatically on the customer receipt and tax invoice for power tools and equipment.',
                    style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
