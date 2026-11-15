import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../models/customer.dart';
import '../../../shared/widgets/action_button.dart';
import '../../../shared/widgets/badge_chip.dart';
import '../providers/pos_providers.dart';

class CustomerModal extends ConsumerStatefulWidget {
  const CustomerModal({super.key});

  @override
  ConsumerState<CustomerModal> createState() => _CustomerModalState();
}

class _CustomerModalState extends ConsumerState<CustomerModal> {
  final TextEditingController _searchController = TextEditingController();
  List<Customer> _customers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers([String query = '']) async {
    setState(() => _isLoading = true);
    final repo = ref.read(customerRepositoryProvider);
    final list = await repo.searchCustomers(query);
    if (mounted) {
      setState(() {
        _customers = list;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final currentCustomer = ref.watch(selectedCustomerProvider);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.badge_outlined, color: colors.safetyOrange, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        'Select Customer / Account',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Search Bar
              TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: _loadCustomers,
                decoration: InputDecoration(
                  hintText: 'Search by contractor name, company, or phone...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _loadCustomers('');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),

              // Customer List
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        itemCount: _customers.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final cust = _customers[index];
                          final isSelected = cust.id == currentCustomer.id;

                          return Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colors.safetyOrange.withValues(alpha: 0.1)
                                  : theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? colors.safetyOrange : colors.cardBorder,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      cust.name,
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  BadgeChip(
                                    label: cust.tier.label,
                                    backgroundColor: cust.tier == CustomerTier.trade
                                        ? colors.charcoal
                                        : cust.tier == CustomerTier.vip
                                            ? colors.safetyOrange
                                            : colors.surfaceVariant,
                                    textColor: cust.tier == CustomerTier.trade ||
                                            cust.tier == CustomerTier.vip
                                        ? Colors.white
                                        : theme.colorScheme.onSurface,
                                  ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Row(
                                  children: [
                                    if (cust.phone != 'N/A') ...[
                                      Icon(Icons.phone_outlined, size: 14, color: colors.subtext),
                                      const SizedBox(width: 4),
                                      Text(cust.phone, style: theme.textTheme.bodySmall),
                                      const SizedBox(width: 12),
                                    ],
                                    if (cust.creditBalance > 0) ...[
                                      Icon(Icons.credit_card, size: 14, color: colors.success),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Credit: ${Formatters.currency(cust.creditBalance)}',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: colors.success,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              trailing: isSelected
                                  ? Icon(Icons.check_circle, color: colors.safetyOrange)
                                  : null,
                              onTap: () {
                                ref
                                    .read(selectedCustomerProvider.notifier)
                                    .selectCustomer(cust);
                                Navigator.of(context).pop();
                              },
                            ),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 16),
              // Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ActionButton(
                    label: 'Use Walk-in Customer',
                    variant: ActionButtonVariant.outline,
                    onPressed: () {
                      ref
                          .read(selectedCustomerProvider.notifier)
                          .selectCustomer(Customer.walkIn);
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
