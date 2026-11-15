import '../../models/app_user.dart';

final List<AppUser> mockUsers = [
  const AppUser(
    id: 'user-01',
    name: 'Alex Miller',
    username: 'alex.m',
    role: UserRole.cashier,
    avatarInitials: 'AM',
    pin: '0000',
  ),
  const AppUser(
    id: 'user-02',
    name: 'Sarah Connor',
    username: 'sarah.c',
    role: UserRole.manager,
    avatarInitials: 'SC',
    pin: '1234',
  ),
  const AppUser(
    id: 'user-03',
    name: 'Marcus Vance',
    username: 'marcus.v',
    role: UserRole.cashier,
    avatarInitials: 'MV',
    pin: '1111',
  ),
];
