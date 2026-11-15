import 'package:flutter/material.dart';
import 'package:pos_system/core/theme/app_colors.dart';

class PinKeypad extends StatelessWidget {
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onClear;
  final VoidCallback onBackspace;

  const PinKeypad({
    super.key,
    required this.onDigitPressed,
    required this.onClear,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildKeyRow(context, ['1', '2', '3']),
        const SizedBox(height: 12),
        _buildKeyRow(context, ['4', '5', '6']),
        const SizedBox(height: 12),
        _buildKeyRow(context, ['7', '8', '9']),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildKeyButton(context, label: 'C', isSpecial: true, onTap: onClear),
            const SizedBox(width: 14),
            _buildKeyButton(context, label: '0', onTap: () => onDigitPressed('0')),
            const SizedBox(width: 14),
            _buildKeyButton(context, icon: Icons.backspace_outlined, isSpecial: true, onTap: onBackspace),
          ],
        ),
      ],
    );
  }

  Widget _buildKeyRow(BuildContext context, List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < keys.length; i++) ...[
          if (i > 0) const SizedBox(width: 14),
          _buildKeyButton(context, label: keys[i], onTap: () => onDigitPressed(keys[i])),
        ],
      ],
    );
  }

  Widget _buildKeyButton(
    BuildContext context, {
    String? label,
    IconData? icon,
    bool isSpecial = false,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).extension<AppColorsExtension>()!;

    return SizedBox(
      width: 76,
      height: 60,
      child: Material(
        color: isSpecial ? colors.inputBackground : colors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.borderLight),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: label != null
                ? Text(
                    label,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: isSpecial ? colors.textSecondary : colors.textPrimary,
                    ),
                  )
                : Icon(icon, color: colors.textSecondary, size: 22),
          ),
        ),
      ),
    );
  }
}
