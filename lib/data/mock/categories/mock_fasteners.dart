import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../models/unit_option.dart';
import '../../../models/variant.dart';

final List<Product> mockFasteners = [
  Product(
    id: 'p-fas-01',
    name: 'Hex Head Bolts Grade 8.8',
    categoryId: 'cat-fasteners',
    categoryName: 'Fasteners',
    icon: Icons.scatter_plot,
    variants: [
      Variant(
        id: 'v-fas-01-zn',
        name: 'M8 x 50mm (Zinc Plated)',
        sku: 'FAS-HEX-M8-50-ZN',
        barcode: '5010010010011',
        attributes: {'size': 'M8 x 50mm', 'finish': 'Zinc'},
        stockQuantity: 120,
        costPrice: 0.15,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 0.40, contractorPrice: 0.30),
          const UnitOption(name: 'box', qtyInBaseUnit: 50, retailPrice: 15.00, contractorPrice: 12.00),
          const UnitOption(name: 'carton', qtyInBaseUnit: 500, retailPrice: 120.00, contractorPrice: 95.00),
        ],
      ),
      Variant(
        id: 'v-fas-01-ss',
        name: 'M8 x 50mm (Stainless A4/316)',
        sku: 'FAS-HEX-M8-50-SS',
        barcode: '5010010010028',
        attributes: {'size': 'M8 x 50mm', 'finish': 'Stainless 316'},
        stockQuantity: 8, // Low stock
        costPrice: 0.45,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 0.95, contractorPrice: 0.75),
          const UnitOption(name: 'box', qtyInBaseUnit: 50, retailPrice: 38.00, contractorPrice: 30.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-fas-02',
    name: 'Drywall Screws Coarse Thread',
    categoryId: 'cat-fasteners',
    categoryName: 'Fasteners',
    icon: Icons.grid_goldenratio,
    variants: [
      Variant(
        id: 'v-fas-02-38',
        name: '3.5 x 38mm Black Phosphate',
        sku: 'FAS-DW-35-38',
        barcode: '5010010020010',
        stockQuantity: 85,
        costPrice: 5.20,
        unitOptions: [
          const UnitOption(name: 'box (1000)', qtyInBaseUnit: 1, retailPrice: 18.25, contractorPrice: 14.50),
          const UnitOption(name: 'outer (8000)', qtyInBaseUnit: 8, retailPrice: 125.00, contractorPrice: 98.00),
        ],
      ),
      Variant(
        id: 'v-fas-02-50',
        name: '3.5 x 50mm Black Phosphate',
        sku: 'FAS-DW-35-50',
        barcode: '5010010020027',
        stockQuantity: 4, // Low stock
        costPrice: 6.80,
        unitOptions: [
          const UnitOption(name: 'box (1000)', qtyInBaseUnit: 1, retailPrice: 22.50, contractorPrice: 18.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-fas-03',
    name: 'Universal Wall Plugs Red / Brown',
    categoryId: 'cat-fasteners',
    categoryName: 'Fasteners',
    icon: Icons.lens_blur,
    variants: [
      Variant(
        id: 'v-fas-03-6mm',
        name: '6mm Red Masonry Plugs',
        sku: 'FAS-PLG-6MM',
        barcode: '5010010030019',
        stockQuantity: 240,
        costPrice: 1.10,
        unitOptions: [
          const UnitOption(name: 'pack (100)', qtyInBaseUnit: 1, retailPrice: 4.50, contractorPrice: 3.20),
          const UnitOption(name: 'box (1000)', qtyInBaseUnit: 10, retailPrice: 36.00, contractorPrice: 28.00),
        ],
      ),
      Variant(
        id: 'v-fas-03-7mm',
        name: '7mm Brown Masonry Plugs',
        sku: 'FAS-PLG-7MM',
        barcode: '5010010030026',
        stockQuantity: 0, // Zero stock
        costPrice: 1.30,
        unitOptions: [
          const UnitOption(name: 'pack (100)', qtyInBaseUnit: 1, retailPrice: 5.20, contractorPrice: 3.80),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-fas-04',
    name: 'Self-Drilling Metal Screws Tek',
    categoryId: 'cat-fasteners',
    categoryName: 'Fasteners',
    icon: Icons.circle_outlined,
    variants: [
      Variant(
        id: 'v-fas-04-tek',
        name: '4.8 x 19mm Hex Head with Washer',
        sku: 'FAS-TEK-48-19',
        barcode: '5010010040018',
        stockQuantity: 65,
        costPrice: 7.20,
        unitOptions: [
          const UnitOption(name: 'box (250)', qtyInBaseUnit: 1, retailPrice: 19.95, contractorPrice: 15.50),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-fas-05',
    name: 'Heavy Duty Shield Anchor Bolts M10',
    categoryId: 'cat-fasteners',
    categoryName: 'Fasteners',
    icon: Icons.anchor,
    variants: [
      Variant(
        id: 'v-fas-05-m10',
        name: 'M10 x 75mm Loose Bolt Type',
        sku: 'FAS-ANC-M10-75',
        barcode: '5010010050017',
        stockQuantity: 42,
        costPrice: 1.20,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 2.80, contractorPrice: 2.10),
          const UnitOption(name: 'box (25)', qtyInBaseUnit: 25, retailPrice: 58.00, contractorPrice: 45.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-fas-06',
    name: 'Penny Mudguard Washers Zinc',
    categoryId: 'cat-fasteners',
    categoryName: 'Fasteners',
    icon: Icons.radio_button_unchecked,
    variants: [
      Variant(
        id: 'v-fas-06-m8',
        name: 'M8 x 30mm OD Form G',
        sku: 'FAS-WSH-M8-30',
        barcode: '5010010060016',
        stockQuantity: 180,
        costPrice: 0.05,
        unitOptions: [
          const UnitOption(name: 'pack (50)', qtyInBaseUnit: 1, retailPrice: 6.50, contractorPrice: 4.80),
        ],
      ),
    ],
  ),
];
