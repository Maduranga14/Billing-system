import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../models/unit_option.dart';
import '../../../models/variant.dart';

final List<Product> mockPowerTools = [
  Product(
    id: 'p-pwr-01',
    name: 'DeWalt 18V XR Brushless Combi Drill',
    categoryId: 'cat-power-tools',
    categoryName: 'Power Tools',
    icon: Icons.hardware,
    variants: [
      Variant(
        id: 'v-pwr-01-bare',
        name: 'Bare Unit (Body Only)',
        sku: 'PWR-DW-18V-BARE',
        barcode: '5010020010010',
        stockQuantity: 12,
        costPrice: 68.00,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 99.00, contractorPrice: 85.00),
        ],
      ),
      Variant(
        id: 'v-pwr-01-kit',
        name: 'Kit with 2x 4.0Ah Batteries & Case',
        sku: 'PWR-DW-18V-KIT',
        barcode: '5010020010027',
        stockQuantity: 6, // Low stock
        costPrice: 145.00,
        unitOptions: [
          const UnitOption(name: 'kit', qtyInBaseUnit: 1, retailPrice: 199.99, contractorPrice: 175.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-pwr-02',
    name: 'Bosch Professional 125mm Angle Grinder',
    categoryId: 'cat-power-tools',
    categoryName: 'Power Tools',
    icon: Icons.settings,
    variants: [
      Variant(
        id: 'v-pwr-02-110',
        name: '110V Site Transformer Model',
        sku: 'PWR-BSH-125-110V',
        barcode: '5010020020019',
        stockQuantity: 0, // Zero stock
        costPrice: 52.00,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 79.50, contractorPrice: 68.00),
        ],
      ),
      Variant(
        id: 'v-pwr-02-240',
        name: '240V Workshop Model',
        sku: 'PWR-BSH-125-240V',
        barcode: '5010020020026',
        stockQuantity: 15,
        costPrice: 48.00,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 76.00, contractorPrice: 65.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-pwr-03',
    name: 'Makita 190mm Circular Saw 1600W',
    categoryId: 'cat-power-tools',
    categoryName: 'Power Tools',
    icon: Icons.handyman,
    variants: [
      Variant(
        id: 'v-pwr-03-cord',
        name: 'Corded 240V 1600W with Guide Rail',
        sku: 'PWR-MAK-190-240V',
        barcode: '5010020030018',
        stockQuantity: 9, // Low stock
        costPrice: 94.00,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 135.00, contractorPrice: 118.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-pwr-04',
    name: 'Milwaukee M18 Heavy Duty Impact Driver',
    categoryId: 'cat-power-tools',
    categoryName: 'Power Tools',
    icon: Icons.offline_bolt,
    variants: [
      Variant(
        id: 'v-pwr-04-bare',
        name: 'M18 FID3-0 Fuel Hex Driver (Bare)',
        sku: 'PWR-MLW-M18-IMP',
        barcode: '5010020040017',
        stockQuantity: 14,
        costPrice: 92.00,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 139.00, contractorPrice: 122.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-pwr-05',
    name: 'Evolution Rage Multi-Material Mitre Saw 255mm',
    categoryId: 'cat-power-tools',
    categoryName: 'Power Tools',
    icon: Icons.precision_manufacturing,
    variants: [
      Variant(
        id: 'v-pwr-05-rage',
        name: '255mm Sliding Compound Mitre Saw',
        sku: 'PWR-EVO-RAGE-255',
        barcode: '5010020050016',
        stockQuantity: 5, // Low stock
        costPrice: 140.00,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 199.00, contractorPrice: 175.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-pwr-06',
    name: 'Bosch Professional SDS Plus Rotary Hammer 800W',
    categoryId: 'cat-power-tools',
    categoryName: 'Power Tools',
    icon: Icons.construction,
    variants: [
      Variant(
        id: 'v-pwr-06-sds',
        name: 'GBH 2-26 SDS+ Hammer 2.7J',
        sku: 'PWR-BSH-GBH-SDS',
        barcode: '5010020060015',
        stockQuantity: 8, // Low stock
        costPrice: 110.00,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 159.00, contractorPrice: 138.00),
        ],
      ),
    ],
  ),
];
