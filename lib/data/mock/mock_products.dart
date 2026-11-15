import '../../models/product.dart';
import 'categories/mock_building.dart';
import 'categories/mock_electrical.dart';
import 'categories/mock_fasteners.dart';
import 'categories/mock_hand_tools.dart';
import 'categories/mock_paint.dart';
import 'categories/mock_plumbing.dart';
import 'categories/mock_power_tools.dart';
import 'categories/mock_safety.dart';

final List<Product> mockProductsData = [
  ...mockFasteners,
  ...mockPowerTools,
  ...mockHandTools,
  ...mockPlumbing,
  ...mockElectrical,
  ...mockPaint,
  ...mockSafety,
  ...mockBuildingMaterials,
];
