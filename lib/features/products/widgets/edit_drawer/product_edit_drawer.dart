import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/models/product.dart';
import 'package:pos_system/models/unit_option.dart';
import 'package:pos_system/models/variant.dart';
import 'package:pos_system/features/products/providers/products_providers.dart';
import 'drawer_header_footer.dart';
import 'tabs/basic_info_tab.dart';
import 'tabs/pricing_tiers_tab.dart';
import 'tabs/serial_warranty_tab.dart';
import 'tabs/stock_reorder_tab.dart';
import 'tabs/units_conversion_tab.dart';
import 'tabs/variants_tab.dart';

class ProductEditDrawer extends ConsumerStatefulWidget {
  final Product? product;
  final VoidCallback onClose;

  const ProductEditDrawer({
    super.key,
    required this.product,
    required this.onClose,
  });

  @override
  ConsumerState<ProductEditDrawer> createState() => _ProductEditDrawerState();
}

class _ProductEditDrawerState extends ConsumerState<ProductEditDrawer>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _skuCtrl;
  late final TextEditingController _barcodeCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _retailPriceCtrl;
  late final TextEditingController _contractorPriceCtrl;
  late final TextEditingController _costPriceCtrl;
  late final TextEditingController _reorderLevelCtrl;
  late final TextEditingController _shelfLocationCtrl;
  late final TextEditingController _warrantyTermsCtrl;

  late String _category;
  late String _supplier;
  late String _baseUnit;
  late List<Variant> _variants;
  late List<UnitOption> _unitOptions;
  late List<QuantityBreak> _quantityBreaks;
  late bool _hasSerialTracking;
  late int _warrantyMonths;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    final p = widget.product;

    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _skuCtrl = TextEditingController(text: p?.sku ?? 'SKU-${DateTime.now().millisecondsSinceEpoch % 10000}');
    _barcodeCtrl = TextEditingController(text: p?.barcode ?? '888000${DateTime.now().millisecondsSinceEpoch % 10000}');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _retailPriceCtrl = TextEditingController(text: p != null ? p.price.toStringAsFixed(2) : '19.90');
    _contractorPriceCtrl = TextEditingController(text: p != null ? p.contractorPrice.toStringAsFixed(2) : '16.50');
    _costPriceCtrl = TextEditingController(text: p != null ? p.costPrice.toStringAsFixed(2) : '11.00');
    _reorderLevelCtrl = TextEditingController(text: p != null ? p.reorderLevel.toStringAsFixed(0) : '10');
    _shelfLocationCtrl = TextEditingController(text: p?.shelfLocation ?? 'Aisle 1, Shelf A');
    _warrantyTermsCtrl = TextEditingController();

    _category = p?.categoryName ?? 'Hand Tools';
    _supplier = p?.supplier ?? 'Apex Industrial Supplies';
    _baseUnit = p?.baseUnit ?? 'pcs';
    _hasSerialTracking = p?.hasSerialTracking ?? false;
    _warrantyMonths = p?.warrantyMonths ?? 12;
    _quantityBreaks = p?.quantityBreaks != null ? List.from(p!.quantityBreaks) : const [
      QuantityBreak(minQty: 10, discountPercent: 5.0),
      QuantityBreak(minQty: 50, discountPercent: 10.0),
    ];

    if (p != null) {
      _variants = List.from(p.variants);
      _unitOptions = List.from(p.defaultVariant.unitOptions);
    } else {
      _unitOptions = [
        UnitOption(name: _baseUnit, qtyInBaseUnit: 1.0, retailPrice: 19.90, contractorPrice: 16.50),
      ];
      _variants = [
        Variant(
          id: 'v_${DateTime.now().millisecondsSinceEpoch}',
          name: 'Standard',
          sku: _skuCtrl.text,
          barcode: _barcodeCtrl.text,
          unitOptions: _unitOptions,
          stockQuantity: 25.0,
          costPrice: 11.00,
        ),
      ];
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameCtrl.dispose();
    _skuCtrl.dispose();
    _barcodeCtrl.dispose();
    _descCtrl.dispose();
    _retailPriceCtrl.dispose();
    _contractorPriceCtrl.dispose();
    _costPriceCtrl.dispose();
    _reorderLevelCtrl.dispose();
    _shelfLocationCtrl.dispose();
    _warrantyTermsCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      _tabController.animateTo(0);
      return;
    }

    final retail = double.tryParse(_retailPriceCtrl.text.trim()) ?? 0.0;
    final contractor = double.tryParse(_contractorPriceCtrl.text.trim()) ?? 0.0;
    final cost = double.tryParse(_costPriceCtrl.text.trim()) ?? 0.0;
    final reorder = double.tryParse(_reorderLevelCtrl.text.trim()) ?? 10.0;

    final updatedVariants = _variants.map((v) {
      final updatedUnits = v.unitOptions.map((u) {
        if (u.qtyInBaseUnit == 1.0) {
          return u.copyWith(name: _baseUnit, retailPrice: retail, contractorPrice: contractor);
        }
        return u;
      }).toList();

      return v.copyWith(unitOptions: updatedUnits, costPrice: cost);
    }).toList();

    final productToSave = Product(
      id: widget.product?.id ?? 'prod_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      categoryId: _category.toLowerCase().replaceAll(' ', '_'),
      categoryName: _category,
      description: _descCtrl.text.trim(),
      icon: widget.product?.icon ?? Icons.build_circle_outlined,
      baseUnit: _baseUnit,
      variants: updatedVariants,
      supplier: _supplier,
      reorderLevel: reorder,
      shelfLocation: _shelfLocationCtrl.text.trim(),
      hasSerialTracking: _hasSerialTracking,
      warrantyMonths: _warrantyMonths,
      quantityBreaks: _quantityBreaks,
    );

    ref.read(productCatalogProvider.notifier).saveProduct(productToSave);
    widget.onClose();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Product "${productToSave.name}" saved successfully!'),
        backgroundColor: context.appColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final categories = ref.watch(productsCategoriesProvider).value ?? ['All'];
    final suppliers = ref.watch(productsSuppliersProvider).value ?? ['All'];
    final isNew = widget.product == null;
    final totalStock = _variants.fold(0.0, (sum, v) => sum + v.stockQuantity);

    return Container(
      width: 520,
      height: double.infinity,
      decoration: BoxDecoration(
        color: colors.cardBackground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(-4, 0),
          ),
        ],
        border: Border(left: BorderSide(color: colors.borderLight)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            DrawerHeaderWidget(isNew: isNew, sku: widget.product?.sku, onClose: widget.onClose),
            Container(
              decoration: BoxDecoration(
                color: colors.inputBackground.withValues(alpha: 0.5),
                border: Border(bottom: BorderSide(color: colors.borderLight)),
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorColor: colors.primary,
                labelColor: colors.primary,
                unselectedLabelColor: colors.textSecondary,
                tabAlignment: TabAlignment.start,
                tabs: const [
                  Tab(text: 'Basic Info'),
                  Tab(text: 'Variants'),
                  Tab(text: 'Units & Conv.'),
                  Tab(text: 'Pricing Tiers'),
                  Tab(text: 'Stock & Reorder'),
                  Tab(text: 'Serial/Warranty'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  BasicInfoTab(
                    nameController: _nameCtrl,
                    skuController: _skuCtrl,
                    barcodeController: _barcodeCtrl,
                    descController: _descCtrl,
                    selectedCategory: _category,
                    selectedSupplier: _supplier,
                    selectedBaseUnit: _baseUnit,
                    categories: categories,
                    suppliers: suppliers,
                    onCategoryChanged: (c) => setState(() => _category = c),
                    onSupplierChanged: (s) => setState(() => _supplier = s),
                    onBaseUnitChanged: (u) => setState(() => _baseUnit = u),
                  ),
                  VariantsTab(
                    variants: _variants,
                    onVariantsChanged: (v) => setState(() => _variants = v),
                    defaultRetailPrice: double.tryParse(_retailPriceCtrl.text) ?? 19.90,
                    defaultContractorPrice: double.tryParse(_contractorPriceCtrl.text) ?? 16.50,
                    baseUnit: _baseUnit,
                  ),
                  UnitsConversionTab(
                    baseUnit: _baseUnit,
                    unitOptions: _unitOptions,
                    onUnitOptionsChanged: (u) => setState(() => _unitOptions = u),
                  ),
                  PricingTiersTab(
                    retailPriceController: _retailPriceCtrl,
                    contractorPriceController: _contractorPriceCtrl,
                    costPriceController: _costPriceCtrl,
                    quantityBreaks: _quantityBreaks,
                    onQuantityBreaksChanged: (qb) => setState(() => _quantityBreaks = qb),
                  ),
                  StockReorderTab(
                    currentStock: totalStock,
                    baseUnit: _baseUnit,
                    reorderLevelController: _reorderLevelCtrl,
                    shelfLocationController: _shelfLocationCtrl,
                  ),
                  SerialWarrantyTab(
                    hasSerialTracking: _hasSerialTracking,
                    onSerialTrackingChanged: (v) => setState(() => _hasSerialTracking = v),
                    warrantyMonths: _warrantyMonths,
                    onWarrantyMonthsChanged: (m) => setState(() => _warrantyMonths = m),
                    warrantyTermsController: _warrantyTermsCtrl,
                  ),
                ],
              ),
            ),
            DrawerFooterWidget(isNew: isNew, onCancel: widget.onClose, onSave: _save),
          ],
        ),
      ),
    );
  }
}
