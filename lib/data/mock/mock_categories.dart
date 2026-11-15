import 'package:flutter/material.dart';
import '../../models/category.dart';

final List<Category> mockCategories = [
  const Category(
    id: 'cat-fasteners',
    name: 'Fasteners',
    icon: Icons.scatter_plot,
    description: 'Hex bolts, drywall screws, wall plugs, masonry fixings',
  ),
  const Category(
    id: 'cat-power-tools',
    name: 'Power Tools',
    icon: Icons.hardware,
    description: 'Drills, angle grinders, circular saws, rotary hammers',
  ),
  const Category(
    id: 'cat-hand-tools',
    name: 'Hand Tools',
    icon: Icons.build,
    description: 'Hammers, tape measures, spirit levels, wrenches',
  ),
  const Category(
    id: 'cat-plumbing',
    name: 'Plumbing',
    icon: Icons.water_drop,
    description: 'uPVC pipes, copper fittings, brass valves, sealing tapes',
  ),
  const Category(
    id: 'cat-electrical',
    name: 'Electrical',
    icon: Icons.electrical_services,
    description: 'Extension reels, twin & earth cables, sockets, conduit',
  ),
  const Category(
    id: 'cat-paint',
    name: 'Paint',
    icon: Icons.format_paint,
    description: 'Trade emulsion, primers, rollers, industrial sealants',
  ),
  const Category(
    id: 'cat-safety',
    name: 'Safety',
    icon: Icons.health_and_safety,
    description: 'Impact goggles, leather rigger gloves, respirators, high-vis',
  ),
  const Category(
    id: 'cat-building',
    name: 'Building Materials',
    icon: Icons.foundation,
    description: 'Dry mix cement, plasterboard, timber battens, insulation',
  ),
];
