import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/pos_providers.dart';

class CategorySelector extends ConsumerWidget {
  const CategorySelector({super.key});

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Power Tools':
        return Icons.hardware;
      case 'Fasteners':
        return Icons.scatter_plot;
      case 'Plumbing':
        return Icons.water_drop;
      case 'Electrical':
        return Icons.electrical_services;
      case 'Paint & Finishing':
        return Icons.format_paint;
      case 'Hand Tools':
        return Icons.build;
      case 'Safety':
        return Icons.health_and_safety;
      default:
        return Icons.grid_view;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return categoriesAsync.when(
      data: (categories) {
        return SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isSelected = cat == selectedCategory;

              return Material(
                color: isSelected ? colors.safetyOrange : theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected ? colors.safetyOrange : colors.cardBorder,
                    width: 1.5,
                  ),
                ),
                elevation: isSelected ? 2 : 0,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    ref.read(selectedCategoryProvider.notifier).setCategory(cat);
                  },
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getCategoryIcon(cat),
                          size: 18,
                          color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          cat,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const SizedBox(height: 52),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
