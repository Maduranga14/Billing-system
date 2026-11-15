import 'package:flutter/material.dart';

enum UserRole {
  cashier('Cashier'),
  manager('Manager');

  final String label;
  const UserRole(this.label);
}

@immutable
class AppUser {
  final String id;
  final String name;
  final String username;
  final UserRole role;
  final String avatarInitials;
  final String pin;

  const AppUser({
    required this.id,
    required this.name,
    required this.username,
    required this.role,
    required this.avatarInitials,
    this.pin = '0000',
  });

  bool get isManager => role == UserRole.manager;

  AppUser copyWith({
    String? id,
    String? name,
    String? username,
    UserRole? role,
    String? avatarInitials,
    String? pin,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      role: role ?? this.role,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      pin: pin ?? this.pin,
    );
  }
}
