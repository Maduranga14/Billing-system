import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/kpi_card.dart';

class PlaceholderPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final List<KpiCard> kpis;
  final Widget? content;

  const PlaceholderPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.primaryActionLabel,
    this.onPrimaryAction,
    this.kpis = const [],
    this.content,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Header Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: colors.safetyOrange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: colors.safetyOrange, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.subtext,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              PrimaryButton(
                label: primaryActionLabel,
                icon: Icons.add,
                height: 48,
                onPressed: onPrimaryAction ?? () {},
              ),
            ],
          ),
          const SizedBox(height: 24),

          // KPI Cards Row if present
          if (kpis.isNotEmpty) ...[
            Row(
              children: [
                for (int i = 0; i < kpis.length; i++) ...[
                  if (i > 0) const SizedBox(width: 16),
                  Expanded(child: kpis[i]),
                ],
              ],
            ),
            const SizedBox(height: 24),
          ],

          // Content Box
          content ??
              AppCard(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 64, color: colors.subtext.withValues(alpha: 0.5)),
                      const SizedBox(height: 16),
                      Text(
                        '$title Module',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This section is wired to the app shell and ready for database integration.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.subtext,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
