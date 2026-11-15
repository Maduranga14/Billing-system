import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/features/reports/models/dashboard_data.dart';
import 'package:pos_system/features/reports/providers/dashboard_providers.dart';

class DashboardTopBar extends ConsumerWidget {
  const DashboardTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final selectedPreset = ref.watch(dateRangePresetProvider);
    final customRange = ref.watch(customDateRangeProvider);

    String dateLabel;
    final now = DateTime.now();
    switch (selectedPreset) {
      case DateRangePreset.today:
        dateLabel = 'Today (${DateFormat('MMM d, yyyy').format(now)})';
        break;
      case DateRangePreset.thisWeek:
        final start = now.subtract(Duration(days: now.weekday - 1));
        dateLabel = 'This Week (${DateFormat('MMM d').format(start)} - ${DateFormat('MMM d').format(now)})';
        break;
      case DateRangePreset.thisMonth:
        dateLabel = 'This Month (${DateFormat('MMMM yyyy').format(now)})';
        break;
      case DateRangePreset.last30Days:
        final start30 = now.subtract(const Duration(days: 30));
        dateLabel = 'Last 30 Days (${DateFormat('MMM d').format(start30)} - ${DateFormat('MMM d').format(now)})';
        break;
      case DateRangePreset.custom:
        if (customRange != null) {
          dateLabel = '${DateFormat('MMM d').format(customRange.start)} - ${DateFormat('MMM d, yyyy').format(customRange.end)}';
        } else {
          dateLabel = 'Select Custom Range';
        }
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        border: Border(bottom: BorderSide(color: colors.borderLight)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Title & Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(Icons.dashboard_outlined, color: colors.primary, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Manager Dashboard',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Live store performance, category margins, inventory alerts & transactions',
                  style: TextStyle(color: colors.textSecondary, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Date Range Controls + Export
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Date Range Button with Menu
              PopupMenuButton<DateRangePreset>(
                tooltip: 'Select date range',
                initialValue: selectedPreset,
                onSelected: (preset) async {
                  if (preset == DateRangePreset.custom) {
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2024),
                      lastDate: DateTime.now(),
                      initialDateRange: customRange ??
                          DateTimeRange(
                            start: DateTime.now().subtract(const Duration(days: 7)),
                            end: DateTime.now(),
                          ),
                    );
                    if (picked != null) {
                      ref.read(customDateRangeProvider.notifier).setCustomRange(picked);
                      ref.read(dateRangePresetProvider.notifier).selectPreset(DateRangePreset.custom);
                    }
                  } else {
                    ref.read(dateRangePresetProvider.notifier).selectPreset(preset);
                  }
                },
                itemBuilder: (context) => [
                  for (final preset in DateRangePreset.values)
                    PopupMenuItem(
                      value: preset,
                      child: Row(
                        children: [
                          Icon(
                            preset == selectedPreset ? Icons.check : Icons.circle_outlined,
                            size: 16,
                            color: preset == selectedPreset ? colors.primary : Colors.transparent,
                          ),
                          const SizedBox(width: 8),
                          Text(preset.label),
                        ],
                      ),
                    ),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: colors.inputBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colors.borderLight),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today_outlined, size: 16, color: colors.textPrimary),
                      const SizedBox(width: 8),
                      Text(
                        dateLabel,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(Icons.arrow_drop_down, size: 18, color: colors.textSecondary),
                    ],
                  ),
                ),
              ),

              // Export Button (Stubbed)
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.download_done, color: Colors.white, size: 18),
                          const SizedBox(width: 10),
                          Text('Exporting $dateLabel report as CSV...'),
                        ],
                      ),
                      backgroundColor: colors.charcoal,
                      duration: const Duration(seconds: 3),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.file_download_outlined, size: 18),
                label: const Text('Export Report'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
