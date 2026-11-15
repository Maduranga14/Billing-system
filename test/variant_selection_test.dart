import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/features/pos/providers/pos_providers.dart';
import 'package:pos_system/features/pos/widgets/product_card.dart';
import 'package:pos_system/features/pos/widgets/product_variant_modal.dart';
import 'package:pos_system/models/product.dart';
import 'package:pos_system/models/unit_option.dart';
import 'package:pos_system/models/variant.dart';

void main() {
  group('Product Variant & Unit Selection Flow', () {
    late Product singleVariantProduct;
    late Product multiVariantProduct;
    late Product multiUnitProduct;

    setUp(() {
      const pcUnit = UnitOption(
        name: 'pcs',
        qtyInBaseUnit: 1.0,
        retailPrice: 5.00,
        contractorPrice: 4.00,
      );
      const boxUnit = UnitOption(
        name: 'box',
        qtyInBaseUnit: 50.0,
        retailPrice: 200.00,
        contractorPrice: 175.00,
      );

      final v1 = Variant(
        id: 'v1',
        name: 'Standard',
        sku: 'HAM-01',
        barcode: '111111',
        unitOptions: const [pcUnit],
        stockQuantity: 20,
        costPrice: 2.50,
      );

      singleVariantProduct = Product(
        id: 'p-single',
        name: 'Claw Hammer 16oz',
        categoryId: 'hand_tools',
        categoryName: 'Hand Tools',
        icon: Icons.handyman,
        variants: [v1],
      );

      final vZinc = Variant(
        id: 'v-zinc',
        name: 'Zinc Plated',
        sku: 'BLT-ZN',
        barcode: '222221',
        unitOptions: const [pcUnit, boxUnit],
        stockQuantity: 100,
        costPrice: 1.00,
      );
      final vSS = Variant(
        id: 'v-ss',
        name: 'Stainless 316',
        sku: 'BLT-SS',
        barcode: '222222',
        unitOptions: const [pcUnit],
        stockQuantity: 50,
        costPrice: 2.00,
      );

      multiVariantProduct = Product(
        id: 'p-multi-var',
        name: 'Hex Bolt M8',
        categoryId: 'fasteners',
        categoryName: 'Fasteners',
        icon: Icons.hardware,
        variants: [vZinc, vSS],
      );

      final vMultiUnitOnly = Variant(
        id: 'v-rope',
        name: 'Nylon Braided',
        sku: 'ROP-01',
        barcode: '333331',
        unitOptions: const [pcUnit, boxUnit],
        stockQuantity: 200,
        costPrice: 10.00,
      );

      multiUnitProduct = Product(
        id: 'p-multi-unit',
        name: 'Nylon Utility Rope',
        categoryId: 'building',
        categoryName: 'Building Materials',
        icon: Icons.linear_scale,
        variants: [vMultiUnitOnly],
      );
    });

    test('Single variant and single unit product does not require selection', () {
      expect(singleVariantProduct.hasMultipleVariants, isFalse);
      expect(singleVariantProduct.hasMultipleUnits, isFalse);
      expect(singleVariantProduct.hasMultipleVariantsOrUnits, isFalse);
    });

    test('Multi-variant and multi-unit products flag require selection correctly', () {
      expect(multiVariantProduct.hasMultipleVariants, isTrue);
      expect(multiVariantProduct.hasMultipleVariantsOrUnits, isTrue);

      expect(multiUnitProduct.hasMultipleVariants, isFalse);
      expect(multiUnitProduct.hasMultipleUnits, isTrue);
      expect(multiUnitProduct.hasMultipleVariantsOrUnits, isTrue);
    });

    testWidgets('Single variant product adds directly on card tap without opening modal', (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: ProductCard(
                product: singleVariantProduct,
                onAddToCart: () {
                  if (singleVariantProduct.hasMultipleVariantsOrUnits) {
                    ProductVariantModal.show(tester.element(find.byType(ProductCard)), singleVariantProduct);
                  } else {
                    container.read(cartProvider.notifier).addProduct(singleVariantProduct);
                  }
                },
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap card
      await tester.tap(find.byType(ProductCard));
      await tester.pumpAndSettle();

      // No modal opened
      expect(find.byType(ProductVariantModal), findsNothing);

      // Cart has 1 item
      final cart = container.read(cartProvider);
      expect(cart.length, 1);
      expect(cart.first.product.id, 'p-single');
    });

    testWidgets('Multi-variant product opens dialog and adds configured item to cart', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final container = ProviderContainer();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => ProductVariantModal.show(context, multiVariantProduct),
                  child: const Text('Open Modal'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Open modal
      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();

      // Verify modal content
      expect(find.byType(ProductVariantModal), findsOneWidget);
      expect(find.text('Hex Bolt M8'), findsOneWidget);
      expect(find.text('SELECT VARIANT (SIZE / GRADE)'), findsOneWidget);
      expect(find.text('Zinc Plated'), findsOneWidget);
      expect(find.text('Stainless 316'), findsOneWidget);
      expect(find.text('SELECT PACKAGING / UNIT'), findsOneWidget);
      expect(find.text('PCS'), findsOneWidget);
      expect(find.text('BOX'), findsOneWidget);

      // Select Stainless 316 variant
      await tester.tap(find.text('Stainless 316'));
      await tester.pumpAndSettle();

      // Tap Add to Cart
      await tester.tap(find.byType(ElevatedButton).last);
      await tester.pumpAndSettle();

      // Modal closed
      expect(find.byType(ProductVariantModal), findsNothing);

      // Verify item in cart
      final cart = container.read(cartProvider);
      expect(cart.length, 1);
      expect(cart.first.variant.name, 'Stainless 316');
    });

    testWidgets('Multi-variant product opens bottom sheet on narrow screens (<700px)', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final container = ProviderContainer();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => ProductVariantModal.show(context, multiVariantProduct),
                  child: const Text('Open Modal'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Open modal
      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();

      // Modal rendered as bottom sheet
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Hex Bolt M8'), findsOneWidget);
    });
  });
}
