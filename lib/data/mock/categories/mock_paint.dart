import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../models/unit_option.dart';
import '../../../models/variant.dart';

final List<Product> mockPaint = [
  Product(
    id: 'p-pnt-01',
    name: 'Dulux Trade High Coverage Vinyl Matt White',
    categoryId: 'cat-paint',
    categoryName: 'Paint',
    icon: Icons.format_paint,
    baseUnit: 'litre',
    variants: [
      Variant(
        id: 'v-pnt-01-5l',
        name: 'Pure Brilliant White 5 Litres',
        sku: 'PNT-DLX-WHT-5L',
        barcode: '5010060010016',
        stockQuantity: 36,
        costPrice: 18.00,
        unitOptions: [
          const UnitOption(name: '5L tub', qtyInBaseUnit: 5, retailPrice: 32.00, contractorPrice: 26.50),
        ],
      ),
      Variant(
        id: 'v-pnt-01-10l',
        name: 'Pure Brilliant White 10 Litres',
        sku: 'PNT-DLX-WHT-10L',
        barcode: '5010060010023',
        stockQuantity: 28,
        costPrice: 31.00,
        unitOptions: [
          const UnitOption(name: '10L tub', qtyInBaseUnit: 10, retailPrice: 54.00, contractorPrice: 44.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-pnt-02',
    name: 'Multi-Purpose Industrial Silicone Sealant',
    categoryId: 'cat-paint',
    categoryName: 'Paint',
    icon: Icons.colorize,
    variants: [
      Variant(
        id: 'v-pnt-02-clr',
        name: 'Clear Sanitary Anti-Mould 310ml',
        sku: 'PNT-SLN-CLR-310',
        barcode: '5010060020015',
        stockQuantity: 110,
        costPrice: 2.40,
        unitOptions: [
          const UnitOption(name: 'tube', qtyInBaseUnit: 1, retailPrice: 6.90, contractorPrice: 5.20),
          const UnitOption(name: 'box (12)', qtyInBaseUnit: 12, retailPrice: 68.00, contractorPrice: 54.00),
        ],
      ),
      Variant(
        id: 'v-pnt-02-wht',
        name: 'White Sanitary Anti-Mould 310ml',
        sku: 'PNT-SLN-WHT-310',
        barcode: '5010060020022',
        stockQuantity: 84,
        costPrice: 2.40,
        unitOptions: [
          const UnitOption(name: 'tube', qtyInBaseUnit: 1, retailPrice: 6.90, contractorPrice: 5.20),
          const UnitOption(name: 'box (12)', qtyInBaseUnit: 12, retailPrice: 68.00, contractorPrice: 54.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-pnt-03',
    name: 'Heavy Duty 9" Paint Roller Frame & Sleeves',
    categoryId: 'cat-paint',
    categoryName: 'Paint',
    icon: Icons.brush,
    variants: [
      Variant(
        id: 'v-pnt-03-set',
        name: '9" Roller Cage + 3 Woven Sleeves Set',
        sku: 'PNT-ROL-SET-9',
        barcode: '5010060030014',
        stockQuantity: 45,
        costPrice: 6.50,
        unitOptions: [
          const UnitOption(name: 'set', qtyInBaseUnit: 1, retailPrice: 15.50, contractorPrice: 12.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-pnt-04',
    name: 'Zinsser B-I-N Shellac-Base Primer Sealer 1L',
    categoryId: 'cat-paint',
    categoryName: 'Paint',
    icon: Icons.layers,
    variants: [
      Variant(
        id: 'v-pnt-04-1l',
        name: '1 Litre Stain Killer & Odour Blocker',
        sku: 'PNT-ZIN-BIN-1L',
        barcode: '5010060040013',
        stockQuantity: 18,
        costPrice: 16.00,
        unitOptions: [
          const UnitOption(name: 'tin', qtyInBaseUnit: 1, retailPrice: 27.95, contractorPrice: 23.50),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-pnt-05',
    name: 'Toupret Interior Ready Mixed Quick Filler 1kg',
    categoryId: 'cat-paint',
    categoryName: 'Paint',
    icon: Icons.texture,
    variants: [
      Variant(
        id: 'v-pnt-05-1kg',
        name: '1kg Tub One-Coat Gap Filler',
        sku: 'PNT-TPT-FIL-1KG',
        barcode: '5010060050012',
        stockQuantity: 30,
        costPrice: 4.80,
        unitOptions: [
          const UnitOption(name: 'tub', qtyInBaseUnit: 1, retailPrice: 9.50, contractorPrice: 7.80),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-pnt-06',
    name: 'FrogTape Multi-Surface Painters Tape 24mm',
    categoryId: 'cat-paint',
    categoryName: 'Paint',
    icon: Icons.crop_portrait,
    variants: [
      Variant(
        id: 'v-pnt-06-tape',
        name: '24mm x 41m Green Clean Removal',
        sku: 'PNT-MSK-FRG-24',
        barcode: '5010060060011',
        stockQuantity: 60,
        costPrice: 3.90,
        unitOptions: [
          const UnitOption(name: 'roll', qtyInBaseUnit: 1, retailPrice: 7.80, contractorPrice: 6.20),
        ],
      ),
    ],
  ),
];
