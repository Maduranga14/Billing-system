import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../models/unit_option.dart';
import '../../../models/variant.dart';

final List<Product> mockSafety = [
  Product(
    id: 'p-saf-01',
    name: 'Heavy Duty Anti-Scratch Safety Goggles Clear',
    categoryId: 'cat-safety',
    categoryName: 'Safety',
    icon: Icons.visibility,
    variants: [
      Variant(
        id: 'v-saf-01-clr',
        name: 'EN 166 1B Clear Impact Protection',
        sku: 'SAF-GOG-CLR',
        barcode: '5010070010015',
        stockQuantity: 75,
        costPrice: 3.20,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 8.50, contractorPrice: 6.50),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-saf-02',
    name: 'Split Cowhide Heavy Leather Rigger Gloves',
    categoryId: 'cat-safety',
    categoryName: 'Safety',
    icon: Icons.pan_tool,
    variants: [
      Variant(
        id: 'v-saf-02-l',
        name: 'Reinforced Palm Size Large (L)',
        sku: 'SAF-GLV-RGR-L',
        barcode: '5010070020014',
        stockQuantity: 130,
        costPrice: 1.80,
        unitOptions: [
          const UnitOption(name: 'pair', qtyInBaseUnit: 1, retailPrice: 5.20, contractorPrice: 3.80),
          const UnitOption(name: 'pack (10)', qtyInBaseUnit: 10, retailPrice: 42.00, contractorPrice: 32.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-saf-03',
    name: 'FFP3 Valved Respirator Dust Masks Pack of 5',
    categoryId: 'cat-safety',
    categoryName: 'Safety',
    icon: Icons.masks,
    variants: [
      Variant(
        id: 'v-saf-03-ffp3',
        name: 'High Filtration Silica & Fine Dust',
        sku: 'SAF-MSK-FFP3-5PK',
        barcode: '5010070030013',
        stockQuantity: 40,
        costPrice: 8.20,
        unitOptions: [
          const UnitOption(name: 'pack (5)', qtyInBaseUnit: 1, retailPrice: 16.90, contractorPrice: 13.50),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-saf-04',
    name: 'Hi-Vis Executive Waistcoat Vest Orange',
    categoryId: 'cat-safety',
    categoryName: 'Safety',
    icon: Icons.shield,
    variants: [
      Variant(
        id: 'v-saf-04-xl',
        name: 'EN ISO 20471 Class 2 Railway Standard (XL)',
        sku: 'SAF-VIS-ORN-XL',
        barcode: '5010070040012',
        stockQuantity: 65,
        costPrice: 3.10,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 6.95, contractorPrice: 5.40),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-saf-05',
    name: 'JSP Evo3 Vented Hard Hat Safety Helmet',
    categoryId: 'cat-safety',
    categoryName: 'Safety',
    icon: Icons.sports_motorsports,
    variants: [
      Variant(
        id: 'v-saf-05-wht',
        name: 'White 3D Precision Wheel Ratchet',
        sku: 'SAF-HLM-EVO3-WHT',
        barcode: '5010070050011',
        stockQuantity: 26,
        costPrice: 7.20,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 14.50, contractorPrice: 11.50),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-saf-06',
    name: 'Heavy Duty Gel Knee Pads with Hard Shell',
    categoryId: 'cat-safety',
    categoryName: 'Safety',
    icon: Icons.accessibility_new,
    variants: [
      Variant(
        id: 'v-saf-06-pad',
        name: 'Non-Marring Gel Cushion Flooring Pads',
        sku: 'SAF-KNE-GEL-SET',
        barcode: '5010070060010',
        stockQuantity: 18,
        costPrice: 12.00,
        unitOptions: [
          const UnitOption(name: 'pair', qtyInBaseUnit: 1, retailPrice: 24.50, contractorPrice: 19.50),
        ],
      ),
    ],
  ),
];
