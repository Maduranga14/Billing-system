import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../models/unit_option.dart';
import '../../../models/variant.dart';

final List<Product> mockElectrical = [
  Product(
    id: 'p-ele-01',
    name: 'Heavy-Duty 3-Core Extension Cable Reel',
    categoryId: 'cat-electrical',
    categoryName: 'Electrical',
    icon: Icons.electrical_services,
    variants: [
      Variant(
        id: 'v-ele-01-25m',
        name: '25m 4-Way Thermal Cut-out Reel',
        sku: 'ELE-EXT-25M',
        barcode: '5010050010017',
        stockQuantity: 22,
        costPrice: 24.00,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 44.95, contractorPrice: 38.00),
        ],
      ),
      Variant(
        id: 'v-ele-01-50m',
        name: '50m Heavy Site Reel 13A',
        sku: 'ELE-EXT-50M',
        barcode: '5010050010024',
        stockQuantity: 6, // Low stock
        costPrice: 42.00,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 78.00, contractorPrice: 65.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-ele-02',
    name: 'Twin & Earth Cable 6242Y 100m Drum',
    categoryId: 'cat-electrical',
    categoryName: 'Electrical',
    icon: Icons.cable,
    baseUnit: 'meter',
    variants: [
      Variant(
        id: 'v-ele-02-15',
        name: '1.5mm² Lighting Cable (100m Drum)',
        sku: 'ELE-CBL-15-100M',
        barcode: '5010050020016',
        stockQuantity: 300,
        costPrice: 0.35,
        unitOptions: [
          const UnitOption(name: 'meter', qtyInBaseUnit: 1, retailPrice: 0.85, contractorPrice: 0.65),
          const UnitOption(name: '100m drum', qtyInBaseUnit: 100, retailPrice: 68.00, contractorPrice: 54.00),
        ],
      ),
      Variant(
        id: 'v-ele-02-25',
        name: '2.5mm² Socket Ring Cable (100m Drum)',
        sku: 'ELE-CBL-25-100M',
        barcode: '5010050020023',
        stockQuantity: 19,
        costPrice: 0.55,
        unitOptions: [
          const UnitOption(name: 'meter', qtyInBaseUnit: 1, retailPrice: 1.25, contractorPrice: 0.95),
          const UnitOption(name: '100m drum', qtyInBaseUnit: 100, retailPrice: 98.00, contractorPrice: 82.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-ele-03',
    name: '13A 2-Gang Switched Double Socket',
    categoryId: 'cat-electrical',
    categoryName: 'Electrical',
    icon: Icons.power,
    variants: [
      Variant(
        id: 'v-ele-03-wht',
        name: 'Moulded White Slim Profile',
        sku: 'ELE-SCK-2G-WHT',
        barcode: '5010050030015',
        stockQuantity: 95,
        costPrice: 1.80,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 5.75, contractorPrice: 4.20),
          const UnitOption(name: 'box (10)', qtyInBaseUnit: 10, retailPrice: 49.00, contractorPrice: 38.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-ele-04',
    name: 'Wago 221 Lever Connectors Assorted Box',
    categoryId: 'cat-electrical',
    categoryName: 'Electrical',
    icon: Icons.alt_route,
    variants: [
      Variant(
        id: 'v-ele-04-box',
        name: 'L-BOXX Mini 100pc Mixed Selection',
        sku: 'ELE-WAG-SET-100',
        barcode: '5010050040014',
        stockQuantity: 32,
        costPrice: 18.00,
        unitOptions: [
          const UnitOption(name: 'box', qtyInBaseUnit: 1, retailPrice: 29.90, contractorPrice: 24.50),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-ele-05',
    name: 'Dry Lining 2-Gang 35mm Back Box',
    categoryId: 'cat-electrical',
    categoryName: 'Electrical',
    icon: Icons.crop_din,
    variants: [
      Variant(
        id: 'v-ele-05-box',
        name: '35mm Depth Plasterboard Box',
        sku: 'ELE-BOX-DRY-2G',
        barcode: '5010050050013',
        stockQuantity: 140,
        costPrice: 0.60,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 1.95, contractorPrice: 1.35),
          const UnitOption(name: 'pack (10)', qtyInBaseUnit: 10, retailPrice: 16.50, contractorPrice: 12.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-ele-06',
    name: 'CAT6 UTP Solid Core Ethernet Cable 305m',
    categoryId: 'cat-electrical',
    categoryName: 'Electrical',
    icon: Icons.lan,
    baseUnit: 'meter',
    variants: [
      Variant(
        id: 'v-ele-06-cat6',
        name: '305m Easy-Pull Reelex Box Violet LSOH',
        sku: 'ELE-DAT-CAT6-305',
        barcode: '5010050060012',
        stockQuantity: 8, // Low stock
        costPrice: 48.00,
        unitOptions: [
          const UnitOption(name: 'box (305m)', qtyInBaseUnit: 305, retailPrice: 94.00, contractorPrice: 78.00),
        ],
      ),
    ],
  ),
];
