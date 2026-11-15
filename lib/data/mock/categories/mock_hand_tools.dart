import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../models/unit_option.dart';
import '../../../models/variant.dart';

final List<Product> mockHandTools = [
  Product(
    id: 'p-tols-01',
    name: 'Stanley FatMax AntiVibe Claw Hammer',
    categoryId: 'cat-hand-tools',
    categoryName: 'Hand Tools',
    icon: Icons.build,
    variants: [
      Variant(
        id: 'v-tols-01-20',
        name: '20oz Rip Claw AntiVibe',
        sku: 'TLS-HMR-20OZ',
        barcode: '5010030010019',
        stockQuantity: 28,
        costPrice: 17.50,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 29.90, contractorPrice: 24.50),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-tols-02',
    name: 'Magnetic Heavy Duty Tape Measure',
    categoryId: 'cat-hand-tools',
    categoryName: 'Hand Tools',
    icon: Icons.straighten,
    variants: [
      Variant(
        id: 'v-tols-02-5m',
        name: '5m / 16ft Blade Armor',
        sku: 'TLS-TAP-5M',
        barcode: '5010030020018',
        stockQuantity: 45,
        costPrice: 7.80,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 14.50, contractorPrice: 11.80),
        ],
      ),
      Variant(
        id: 'v-tols-02-8m',
        name: '8m / 26ft Magnetic Tip',
        sku: 'TLS-TAP-8M',
        barcode: '5010030020025',
        stockQuantity: 38,
        costPrice: 10.50,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 19.50, contractorPrice: 16.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-tols-03',
    name: 'Stabila Box Beam Spirit Level',
    categoryId: 'cat-hand-tools',
    categoryName: 'Hand Tools',
    icon: Icons.view_column,
    variants: [
      Variant(
        id: 'v-tols-03-600',
        name: '600mm Type 70 Professional',
        sku: 'TLS-LVL-600MM',
        barcode: '5010030030017',
        stockQuantity: 22,
        costPrice: 18.00,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 28.50, contractorPrice: 23.50),
        ],
      ),
      Variant(
        id: 'v-tols-03-1200',
        name: '1200mm Type 70 Professional',
        sku: 'TLS-LVL-1200MM',
        barcode: '5010030030024',
        stockQuantity: 7, // Low stock
        costPrice: 26.00,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 42.00, contractorPrice: 35.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-tols-04',
    name: 'Bahco Ergo Adjustable Wrench Phosphated',
    categoryId: 'cat-hand-tools',
    categoryName: 'Hand Tools',
    icon: Icons.handyman_outlined,
    variants: [
      Variant(
        id: 'v-tols-04-8in',
        name: '8" / 200mm Jaw Opening 27mm',
        sku: 'TLS-WRN-8IN',
        barcode: '5010030040016',
        stockQuantity: 30,
        costPrice: 14.00,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 24.50, contractorPrice: 20.00),
        ],
      ),
      Variant(
        id: 'v-tols-04-10in',
        name: '10" / 250mm Jaw Opening 31mm',
        sku: 'TLS-WRN-10IN',
        barcode: '5010030040023',
        stockQuantity: 19,
        costPrice: 18.50,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 31.00, contractorPrice: 25.50),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-tols-05',
    name: 'Irwin Marples Bevel Edge Wood Chisel Set',
    categoryId: 'cat-hand-tools',
    categoryName: 'Hand Tools',
    icon: Icons.carpenter,
    variants: [
      Variant(
        id: 'v-tols-05-set',
        name: 'Set of 4 (6, 12, 18, 25mm)',
        sku: 'TLS-CHSL-SET-4',
        barcode: '5010030050015',
        stockQuantity: 11,
        costPrice: 25.00,
        unitOptions: [
          const UnitOption(name: 'set', qtyInBaseUnit: 1, retailPrice: 42.00, contractorPrice: 35.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-tols-06',
    name: 'Heavy Duty Retractable Utility Knife',
    categoryId: 'cat-hand-tools',
    categoryName: 'Hand Tools',
    icon: Icons.edit_attributes,
    variants: [
      Variant(
        id: 'v-tols-06-knf',
        name: 'Zinc Body with 5 Spare Blades',
        sku: 'TLS-KNF-UTIL-ZN',
        barcode: '5010030060014',
        stockQuantity: 55,
        costPrice: 3.50,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 7.95, contractorPrice: 6.20),
        ],
      ),
    ],
  ),
];
