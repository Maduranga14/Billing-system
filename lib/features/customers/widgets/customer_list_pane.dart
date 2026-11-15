import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import '../providers/customers_providers.dart';
import 'customer_tile.dart';

class CustomerListPane extends ConsumerStatefulWidget {
  const CustomerListPane({super.key});

  @override
  ConsumerState<CustomerListPane> createState() => _CustomerListPaneState();
}

class _CustomerListPaneState extends ConsumerState<CustomerListPane> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: ref.read(customerSearchQueryProvider));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final customers = ref.watch(filteredCustomersListProvider);
    final selectedCustomer = ref.watch(selectedCustomerDetailProvider);
    final activeFilter = ref.watch(customerFilterProvider);

    return Container(
      decoration: BoxDecoration(
        color: colors.cardBackground,
        border: Border(right: BorderSide(color: colors.borderLight)),
      ),
      child: Column(
        children: [
          // Search & Filter Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.borderLight)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Search Input
                SizedBox(
                  height: 46,
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (val) {
                      ref.read(customerSearchQueryProvider.notifier).setQuery(val);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search by name, company, phone...',
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
                      prefixIcon: Icon(Icons.search, color: colors.textSecondary, size: 20),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: colors.textSecondary, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                ref.read(customerSearchQueryProvider.notifier).clear();
                                setState(() {});
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: colors.inputBackground,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: colors.borderLight),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: colors.borderLight),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: colors.primary, width: 2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Filter Chips: All, Active, Overdue
                Row(
                  children: [
                    _buildFilterChip('All', CustomerFilter.all, activeFilter),
                    const SizedBox(width: 8),
                    _buildFilterChip('Active', CustomerFilter.active, activeFilter),
                    const SizedBox(width: 8),
                    _buildFilterChip('Overdue', CustomerFilter.overdue, activeFilter, isDanger: true),
                  ],
                ),
              ],
            ),
          ),

          // Customers List
          Expanded(
            child: customers.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_search_outlined, size: 48, color: colors.textSecondary.withValues(alpha: 0.5)),
                          const SizedBox(height: 12),
                          Text(
                            'No customers match filter',
                            style: theme.textTheme.titleSmall?.copyWith(color: colors.textPrimary, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try clearing the search or changing the filter chip.',
                            style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: customers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final c = customers[index];
                      final isSelected = selectedCustomer?.id == c.id;

                      return CustomerTile(
                        customer: c,
                        isSelected: isSelected,
                        onTap: () {
                          ref.read(selectedCustomerIdProvider.notifier).select(c.id);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    CustomerFilter filter,
    CustomerFilter active, {
    bool isDanger = false,
  }) {
    final colors = context.appColors;
    final isSelected = active == filter;

    Color chipBg;
    Color chipText;
    Color chipBorder;

    if (isSelected) {
      if (isDanger) {
        chipBg = colors.danger;
        chipText = Colors.white;
        chipBorder = colors.danger;
      } else {
        chipBg = colors.primary;
        chipText = Colors.white;
        chipBorder = colors.primary;
      }
    } else {
      chipBg = colors.inputBackground;
      chipText = isDanger ? colors.danger : colors.textPrimary;
      chipBorder = isDanger ? colors.danger.withValues(alpha: 0.3) : colors.borderLight;
    }

    return InkWell(
      onTap: () {
        ref.read(customerFilterProvider.notifier).setFilter(filter);
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: chipBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: chipBorder),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: chipText,
          ),
        ),
      ),
    );
  }
}
