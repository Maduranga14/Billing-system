import 'package:flutter/material.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';

class BasicInfoTab extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController skuController;
  final TextEditingController barcodeController;
  final TextEditingController descController;
  final String selectedCategory;
  final String selectedSupplier;
  final String selectedBaseUnit;
  final List<String> categories;
  final List<String> suppliers;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onSupplierChanged;
  final ValueChanged<String> onBaseUnitChanged;

  const BasicInfoTab({
    super.key,
    required this.nameController,
    required this.skuController,
    required this.barcodeController,
    required this.descController,
    required this.selectedCategory,
    required this.selectedSupplier,
    required this.selectedBaseUnit,
    required this.categories,
    required this.suppliers,
    required this.onCategoryChanged,
    required this.onSupplierChanged,
    required this.onBaseUnitChanged,
  });

  static const List<String> baseUnits = [
    'pcs',
    'meter',
    'kg',
    'roll',
    'box',
    'carton',
    'litre',
    'set',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final catItems = categories.where((c) => c != 'All').toList();
    final supItems = suppliers.where((s) => s != 'All').toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Name
          TextFormField(
            controller: nameController,
            decoration: InputDecoration(
              labelText: 'Product Name *',
              hintText: 'e.g. DeWalt 20V Cordless Hammer Drill',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              prefixIcon: Icon(Icons.label_outline, color: colors.primary),
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Product name is required' : null,
          ),
          const SizedBox(height: 16),

          // Category Dropdown
          DropdownButtonFormField<String>(
            initialValue: catItems.contains(selectedCategory) ? selectedCategory : catItems.firstOrNull,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Category *',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            items: catItems.map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (val) {
              if (val != null) onCategoryChanged(val);
            },
            validator: (v) => v == null ? 'Please select a category' : null,
          ),
          const SizedBox(height: 16),

          // Supplier Dropdown
          DropdownButtonFormField<String>(
            initialValue: supItems.contains(selectedSupplier) ? selectedSupplier : supItems.firstOrNull,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Primary Supplier',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            items: supItems.map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (val) {
              if (val != null) onSupplierChanged(val);
            },
          ),
          const SizedBox(height: 16),

          // Base Unit & Default SKU Row
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: baseUnits.contains(selectedBaseUnit) ? selectedBaseUnit : baseUnits.first,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Base Unit *',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  items: baseUnits.map((u) => DropdownMenuItem(value: u, child: Text(u, overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (val) {
                    if (val != null) onBaseUnitChanged(val);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: skuController,
                  decoration: InputDecoration(
                    labelText: 'Primary SKU *',
                    hintText: 'e.g. DW-DCD996',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'SKU is required' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Barcode Field
          TextFormField(
            controller: barcodeController,
            decoration: InputDecoration(
              labelText: 'Barcode / EAN-13 *',
              hintText: 'e.g. 888645000101',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              suffixIcon: Icon(Icons.qr_code, color: colors.textSecondary),
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Barcode is required' : null,
          ),
          const SizedBox(height: 16),

          // Description
          TextFormField(
            controller: descController,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Description / Technical Notes',
              hintText: 'Add product specifications, materials, or warranty details...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }
}
