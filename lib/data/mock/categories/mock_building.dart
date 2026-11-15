import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../models/unit_option.dart';
import '../../../models/variant.dart';

final List<Product> mockBuildingMaterials = [
  Product(
    id: 'p-bld-01',
    name: 'Blue Circle Postcrete Quick Setting 20kg',
    categoryId: 'cat-building',
    categoryName: 'Building Materials',
    icon: Icons.foundation,
    baseUnit: 'bag',
    variants: [
      Variant(
        id: 'v-bld-01-20kg',
        name: '20kg Weatherproof Plastic Bag',
        sku: 'BLD-CEM-PST-20KG',
        barcode: '5010080010014',
        stockQuantity: 180,
        costPrice: 4.10,
        unitOptions: [
          const UnitOption(name: 'bag', qtyInBaseUnit: 1, retailPrice: 7.20, contractorPrice: 5.90),
          const UnitOption(name: 'pallet (50 bags)', qtyInBaseUnit: 50, retailPrice: 320.00, contractorPrice: 275.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-bld-02',
    name: 'Knauf Square Edge Plasterboard 2400 x 1200 x 12.5mm',
    categoryId: 'cat-building',
    categoryName: 'Building Materials',
    icon: Icons.dashboard,
    baseUnit: 'sheet',
    variants: [
      Variant(
        id: 'v-bld-02-std',
        name: '12.5mm Standard Wallboard 2.4m x 1.2m',
        sku: 'BLD-PLB-125-24M',
        barcode: '5010080020013',
        stockQuantity: 95,
        costPrice: 6.80,
        unitOptions: [
          const UnitOption(name: 'sheet', qtyInBaseUnit: 1, retailPrice: 11.50, contractorPrice: 9.20),
          const UnitOption(name: 'pack (40 sheets)', qtyInBaseUnit: 40, retailPrice: 420.00, contractorPrice: 345.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-bld-03',
    name: 'Treated Roofing Timber Batten 25 x 50mm x 3.6m',
    categoryId: 'cat-building',
    categoryName: 'Building Materials',
    icon: Icons.view_headline,
    baseUnit: 'meter',
    variants: [
      Variant(
        id: 'v-bld-03-36',
        name: 'BS 5534 Graded Green Treated (3.6m Length)',
        sku: 'BLD-TMB-BAT-36M',
        barcode: '5010080030012',
        stockQuantity: 240,
        costPrice: 0.70,
        unitOptions: [
          const UnitOption(name: 'meter', qtyInBaseUnit: 1, retailPrice: 1.45, contractorPrice: 1.15),
          const UnitOption(name: 'length (3.6m)', qtyInBaseUnit: 3.6, retailPrice: 5.20, contractorPrice: 4.10),
          const UnitOption(name: 'bundle (10x)', qtyInBaseUnit: 36, retailPrice: 48.00, contractorPrice: 38.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-bld-04',
    name: 'Expanding Polyurethane Foam Aerosol 750ml',
    categoryId: 'cat-building',
    categoryName: 'Building Materials',
    icon: Icons.cloud,
    variants: [
      Variant(
        id: 'v-bld-04-straw',
        name: 'Hand Held Straw Foam 750ml',
        sku: 'BLD-FOM-STR-750',
        barcode: '5010080040011',
        stockQuantity: 64,
        costPrice: 3.80,
        unitOptions: [
          const UnitOption(name: 'can', qtyInBaseUnit: 1, retailPrice: 8.90, contractorPrice: 7.20),
        ],
      ),
      Variant(
        id: 'v-bld-04-gun',
        name: 'Gun Grade High Yield 750ml',
        sku: 'BLD-FOM-GUN-750',
        barcode: '5010080040028',
        stockQuantity: 3, // Low stock
        costPrice: 4.40,
        unitOptions: [
          const UnitOption(name: 'can', qtyInBaseUnit: 1, retailPrice: 9.80, contractorPrice: 7.90),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-bld-05',
    name: 'SuperFOIL Multi-Foil Insulation 1.5m x 10m',
    categoryId: 'cat-building',
    categoryName: 'Building Materials',
    icon: Icons.wb_sunny_outlined,
    baseUnit: 'roll',
    variants: [
      Variant(
        id: 'v-bld-05-15m',
        name: 'SF19+ Multi-Layer Thermal Blanket 15m²',
        sku: 'BLD-INS-FOL-15M',
        barcode: '5010080050010',
        stockQuantity: 12,
        costPrice: 55.00,
        unitOptions: [
          const UnitOption(name: 'roll (15m²)', qtyInBaseUnit: 1, retailPrice: 89.00, contractorPrice: 76.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-bld-06',
    name: 'Damp Proof Membrane DPM 300 Micron 4m x 25m',
    categoryId: 'cat-building',
    categoryName: 'Building Materials',
    icon: Icons.waves,
    baseUnit: 'roll',
    variants: [
      Variant(
        id: 'v-bld-06-dpm',
        name: '1200 Gauge BBA Heavy Duty Polythene',
        sku: 'BLD-DPM-1200G',
        barcode: '5010080060019',
        stockQuantity: 15,
        costPrice: 38.00,
        unitOptions: [
          const UnitOption(name: 'roll (100m²)', qtyInBaseUnit: 1, retailPrice: 65.00, contractorPrice: 52.00),
        ],
      ),
    ],
  ),
];
