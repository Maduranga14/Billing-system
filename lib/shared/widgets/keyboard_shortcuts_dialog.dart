import 'package:flutter/material.dart';
import '../../core/theme/theme_extensions.dart';

class KeyboardShortcutsDialog extends StatelessWidget {
  const KeyboardShortcutsDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const KeyboardShortcutsDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    final shortcuts = [
      {'key': 'F1', 'label': 'Keyboard Shortcuts Help', 'desc': 'Open this quick reference dialog'},
      {'key': 'F2', 'label': 'Product Search / Barcode', 'desc': 'Focus search bar to scan or type SKU/Name'},
      {'key': 'F4', 'label': 'Customer Selector', 'desc': 'Switch customer account and apply contractor tiers'},
      {'key': 'F8', 'label': 'Quick Payment / Checkout', 'desc': 'Open payment modal for tender and receipt'},
      {'key': 'F9', 'label': 'Park / Recall Sale', 'desc': 'Park current cart or recall held customer orders'},
      {'key': '0 - 9', 'label': 'Numeric Keypad', 'desc': 'Type PIN at login screen & cash amounts in tender'},
      {'key': 'Backspace', 'label': 'Delete / Erase', 'desc': 'Clear last entered PIN digit or cash input'},
      {'key': 'Enter', 'label': 'Confirm / Submit', 'desc': 'Submit PIN, open shift float, or confirm checkout'},
      {'key': 'Esc', 'label': 'Cancel / Close', 'desc': 'Dismiss open dialogs, clear input or cancel modal'},
    ];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: colors.cardBackground,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.keyboard_outlined, color: colors.primary, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'POS Terminal Keyboard Shortcuts',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Hardware POS rapid keys for hands-on-keyboard operations',
                                style: TextStyle(color: colors.textSecondary, fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: colors.borderLight),
              const SizedBox(height: 12),

              // Shortcuts List
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: shortcuts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final s = shortcuts[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: colors.inputBackground.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: colors.borderLight),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: colors.cardBackground,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: colors.primary.withValues(alpha: 0.4), width: 1.5),
                            ),
                            child: Text(
                              s['key']!,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colors.primary,
                                fontFamily: 'monospace',
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s['label']!,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: colors.textPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  s['desc']!,
                                  style: TextStyle(color: colors.textSecondary, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Got It'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
