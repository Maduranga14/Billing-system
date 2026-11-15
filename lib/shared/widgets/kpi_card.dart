import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'app_card.dart';

class KpiCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final double? trendPercent; // e.g. +12.5 or -3.2
  final String? trendSubtitle;
  final Color? iconColor;
  final Color? iconBackgroundColor;

  const KpiCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.trendPercent,
    this.trendSubtitle,
    this.iconColor,
    this.iconBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    final isPositive = (trendPercent ?? 0) >= 0;
    final trendColor = isPositive ? colors.success : colors.danger;
    final trendIcon = isPositive ? Icons.trending_up : Icons.trending_down;

    final resolvedIconColor = iconColor ?? colors.safetyOrange;
    final resolvedIconBg = iconBackgroundColor ?? colors.safetyOrange.withValues(alpha: 0.12);

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: resolvedIconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: resolvedIconColor, size: 24),
              ),
              if (trendPercent != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: trendColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(trendIcon, color: trendColor, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${isPositive ? '+' : ''}${trendPercent!.toStringAsFixed(1)}%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: trendColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.subtext,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.priceColor,
                  letterSpacing: -0.5,
                ),
              ),
              if (trendSubtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  trendSubtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.subtext,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
