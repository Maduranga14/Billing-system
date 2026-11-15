import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class NumPad extends StatelessWidget {
  final ValueChanged<String> onKeyPress;
  final VoidCallback onClear;
  final VoidCallback onBackspace;
  final VoidCallback? onSubmit;
  final String submitLabel;

  const NumPad({
    super.key,
    required this.onKeyPress,
    required this.onClear,
    required this.onBackspace,
    this.onSubmit,
    this.submitLabel = 'Enter',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    final keys = [
      ['7', '8', '9'],
      ['4', '5', '6'],
      ['1', '2', '3'],
      ['C', '0', '.'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in keys) ...[
          Row(
            children: [
              for (final key in row) ...[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: key == 'C'
                              ? colors.danger.withValues(alpha: 0.15)
                              : colors.surfaceVariant,
                          foregroundColor:
                              key == 'C' ? colors.danger : theme.colorScheme.onSurface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: colors.cardBorder),
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () {
                          if (key == 'C') {
                            onClear();
                          } else {
                            onKeyPress(key);
                          }
                        },
                        child: Text(
                          key,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: key == 'C' ? colors.danger : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: SizedBox(
                  height: 56,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colors.cardBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: onBackspace,
                    child: Icon(Icons.backspace_outlined, color: theme.colorScheme.onSurface),
                  ),
                ),
              ),
            ),
            if (onSubmit != null)
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.safetyOrange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: onSubmit,
                      child: Text(
                        submitLabel,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
