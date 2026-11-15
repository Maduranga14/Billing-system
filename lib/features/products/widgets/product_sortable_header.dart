import 'package:flutter/material.dart';
import '../../../core/theme/theme_extensions.dart';
import '../providers/products_providers.dart';

class ProductSortableHeader extends StatelessWidget {
  final String label;
  final ProductSortColumn column;
  final ProductSortColumn activeCol;
  final bool isAsc;
  final bool numeric;
  final VoidCallback onTap;

  const ProductSortableHeader({
    super.key,
    required this.label,
    required this.column,
    required this.activeCol,
    required this.isAsc,
    required this.onTap,
    this.numeric = false,
  });

  DataColumn toDataColumn(BuildContext context) {
    final colors = context.appColors;
    final isActive = activeCol == column;

    return DataColumn(
      numeric: numeric,
      label: InkWell(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                color: isActive ? colors.primary : colors.textPrimary,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              isActive
                  ? (isAsc ? Icons.arrow_upward : Icons.arrow_downward)
                  : Icons.unfold_more,
              size: 16,
              color: isActive ? colors.primary : colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
