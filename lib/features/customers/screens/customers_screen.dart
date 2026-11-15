import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import '../providers/customers_providers.dart';
import '../widgets/customer_detail_pane.dart';
import '../widgets/customer_list_pane.dart';

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final selectedCustomer = ref.watch(selectedCustomerDetailProvider);

    return Scaffold(
      backgroundColor: colors.background,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Pane (35% width)
          const Expanded(
            flex: 35,
            child: CustomerListPane(),
          ),

          // Right Pane (65% width)
          Expanded(
            flex: 65,
            child: CustomerDetailPane(customer: selectedCustomer),
          ),
        ],
      ),
    );
  }
}
