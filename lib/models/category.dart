import 'package:flutter/material.dart';

@immutable
class Category {
  final String id;
  final String name;
  final IconData icon;
  final String description;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    this.description = '',
  });

  Category copyWith({
    String? id,
    String? name,
    IconData? icon,
    String? description,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      description: description ?? this.description,
    );
  }
}
