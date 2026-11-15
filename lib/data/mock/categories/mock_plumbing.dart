import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../models/unit_option.dart';
import '../../../models/variant.dart';

final List<Product> mockPlumbing = [
  Product(
    id: 'p-plm-01',
    name: 'Rigid uPVC Waste Pipe 3m Length',
    categoryId: 'cat-plumbing',
    categoryName: 'Plumbing',
    icon: Icons.water_drop,
    baseUnit: 'meter',
    variants: [
      Variant(
        id: 'v-plm-01-32',
        name: '32mm x 3m Solvent Weld White',
        sku: 'PLM-PVC-32-3M',
        barcode: '5010040010018',
        stockQuantity: 90,
        costPrice: 3.20,
        unitOptions: [
          const UnitOption(name: 'meter', qtyInBaseUnit: 1, retailPrice: 3.50, contractorPrice: 2.80),
          const UnitOption(name: '3m pipe', qtyInBaseUnit: 3, retailPrice: 9.80, contractorPrice: 7.90),
        ],
      ),
      Variant(
        id: 'v-plm-01-50',
        name: '50mm x 3m Solvent Weld White',
        sku: 'PLM-PVC-50-3M',
        barcode: '5010040010025',
        stockQuantity: 62,
        costPrice: 5.10,
        unitOptions: [
          const UnitOption(name: 'meter', qtyInBaseUnit: 1, retailPrice: 5.20, contractorPrice: 4.20),
          const UnitOption(name: '3m pipe', qtyInBaseUnit: 3, retailPrice: 14.20, contractorPrice: 11.50),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-plm-02',
    name: 'Brass Lever Full Bore Ball Valve',
    categoryId: 'cat-plumbing',
    categoryName: 'Plumbing',
    icon: Icons.plumbing,
    variants: [
      Variant(
        id: 'v-plm-02-12',
        name: '1/2" Female BSP Lever Valve',
        sku: 'PLM-VAL-BRS-12',
        barcode: '5010040020017',
        stockQuantity: 40,
        costPrice: 4.20,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 9.90, contractorPrice: 7.90),
        ],
      ),
      Variant(
        id: 'v-plm-02-34',
        name: '3/4" Female BSP Lever Valve',
        sku: 'PLM-VAL-BRS-34',
        barcode: '5010040020024',
        stockQuantity: 34,
        costPrice: 7.10,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 16.50, contractorPrice: 13.20),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-plm-03',
    name: 'PTFE Thread Seal Plumber Tape',
    categoryId: 'cat-plumbing',
    categoryName: 'Plumbing',
    icon: Icons.adjust,
    variants: [
      Variant(
        id: 'v-plm-03-roll',
        name: '12mm x 12m Standard White',
        sku: 'PLM-TAPE-PTFE-12',
        barcode: '5010040030016',
        stockQuantity: 320,
        costPrice: 0.25,
        unitOptions: [
          const UnitOption(name: 'roll', qtyInBaseUnit: 1, retailPrice: 1.25, contractorPrice: 0.85),
          const UnitOption(name: 'pack (10)', qtyInBaseUnit: 10, retailPrice: 9.90, contractorPrice: 7.50),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-plm-04',
    name: 'Speedfit Push-Fit Equal Elbow 15mm',
    categoryId: 'cat-plumbing',
    categoryName: 'Plumbing',
    icon: Icons.turn_sharp_right,
    variants: [
      Variant(
        id: 'v-plm-04-15',
        name: '15mm 90 Degree Plastic Elbow',
        sku: 'PLM-FIT-ELB-15',
        barcode: '5010040040015',
        stockQuantity: 110,
        costPrice: 1.30,
        unitOptions: [
          const UnitOption(name: 'pcs', qtyInBaseUnit: 1, retailPrice: 3.20, contractorPrice: 2.40),
          const UnitOption(name: 'bag (10)', qtyInBaseUnit: 10, retailPrice: 28.00, contractorPrice: 21.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-plm-05',
    name: 'Table X Copper Pipe 15mm x 3m Tube',
    categoryId: 'cat-plumbing',
    categoryName: 'Plumbing',
    icon: Icons.cable,
    baseUnit: 'meter',
    variants: [
      Variant(
        id: 'v-plm-05-15',
        name: '15mm Half Hard Copper Tube',
        sku: 'PLM-COP-15-3M',
        barcode: '5010040050014',
        stockQuantity: 45,
        costPrice: 5.80,
        unitOptions: [
          const UnitOption(name: 'meter', qtyInBaseUnit: 1, retailPrice: 6.90, contractorPrice: 5.60),
          const UnitOption(name: '3m tube', qtyInBaseUnit: 3, retailPrice: 19.50, contractorPrice: 16.00),
        ],
      ),
    ],
  ),
  Product(
    id: 'p-plm-06',
    name: 'Solvent Weld Cement Adhesive 250ml',
    categoryId: 'cat-plumbing',
    categoryName: 'Plumbing',
    icon: Icons.water,
    variants: [
      Variant(
        id: 'v-plm-06-250',
        name: '250ml Tin with Integral Applicator',
        sku: 'PLM-ADH-SLV-250',
        barcode: '5010040060013',
        stockQuantity: 48,
        costPrice: 3.80,
        unitOptions: [
          const UnitOption(name: 'tin', qtyInBaseUnit: 1, retailPrice: 8.50, contractorPrice: 6.80),
        ],
      ),
    ],
  ),
];
