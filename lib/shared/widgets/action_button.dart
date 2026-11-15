import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum ActionButtonVariant {
  primary,
  secondary,
  outline,
  danger,
}

class ActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? shortcutKey; // e.g. "F8"
  final VoidCallback? onPressed;
  final ActionButtonVariant variant;
  final double height;
  final bool isExpanded;

  const ActionButton({
    super.key,
    required this.label,
    this.icon,
    this.shortcutKey,
    this.onPressed,
    this.variant = ActionButtonVariant.primary,
    this.height = 52.0,
    this.isExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    Color bg;
    Color fg;
    BorderSide border = BorderSide.none;

    switch (variant) {
      case ActionButtonVariant.primary:
        bg = colors.safetyOrange;
        fg = Colors.white;
        break;
      case ActionButtonVariant.secondary:
        bg = colors.charcoal;
        fg = Colors.white;
        break;
      case ActionButtonVariant.outline:
        bg = Colors.transparent;
        fg = theme.colorScheme.onSurface;
        border = BorderSide(color: colors.cardBorder, width: 1.5);
        break;
      case ActionButtonVariant.danger:
        bg = colors.danger;
        fg = Colors.white;
        break;
    }

    final buttonChild = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 8),
        ],
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: fg,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (shortcutKey != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: fg.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              shortcutKey!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );

    final button = Material(
      color: onPressed == null ? bg.withValues(alpha: 0.4) : bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: border,
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: height,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          child: buttonChild,
        ),
      ),
    );

    if (isExpanded) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}
