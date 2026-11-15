import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/data/mock/mock_users.dart';
import 'package:pos_system/models/app_user.dart';
import 'package:pos_system/models/shift.dart';

// All Users Provider
final allUsersProvider = Provider<List<AppUser>>((ref) {
  return mockUsers;
});

// Currently Selected User on the Login PIN Screen
class SelectedLoginUserNotifier extends Notifier<AppUser> {
  @override
  AppUser build() => mockUsers.first;

  void selectUser(AppUser user) => state = user;
}

final selectedLoginUserProvider =
    NotifierProvider<SelectedLoginUserNotifier, AppUser>(SelectedLoginUserNotifier.new);

// Current Logged-in User
class CurrentUserNotifier extends Notifier<AppUser?> {
  @override
  AppUser? build() {
    // Default to Alex Miller (Cashier) or null depending on auth flow.
    // For seamless initial load and testing, we initialize as logged-in or null.
    // To require PIN login, default is null.
    return null;
  }

  bool loginWithPin(AppUser user, String enteredPin) {
    if (user.pin == enteredPin) {
      state = user;
      return true;
    }
    return false;
  }

  void setUser(AppUser user) {
    state = user;
  }

  void logout() {
    state = null;
  }
}

final currentUserProvider =
    NotifierProvider<CurrentUserNotifier, AppUser?>(CurrentUserNotifier.new);

// Current Register Shift
class CurrentShiftNotifier extends Notifier<Shift?> {
  @override
  Shift? build() {
    return null;
  }

  void openShift({
    required AppUser user,
    required double startingCashFloat,
    String? notes,
  }) {
    final shiftId = 'SFT-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
    state = Shift(
      id: shiftId,
      userId: user.id,
      userName: user.name,
      userRole: user.role,
      startTime: DateTime.now(),
      startingCashFloat: startingCashFloat,
      cashSales: 485.50, // realistic mock seed for demonstration
      cardSales: 1240.00,
      payNowSales: 312.40,
      onAccountSales: 620.00,
      notes: notes,
      isOpen: true,
    );
  }

  void closeShift({required double countedCash, String? notes}) {
    if (state != null) {
      state = state!.copyWith(
        endTime: DateTime.now(),
        countedCash: countedCash,
        notes: notes ?? state!.notes,
        isOpen: false,
      );
    }
  }

  void recordPayment({
    required String method,
    required double amount,
  }) {
    if (state == null) return;
    switch (method.toLowerCase()) {
      case 'cash':
        state = state!.copyWith(cashSales: state!.cashSales + amount);
        break;
      case 'card':
        state = state!.copyWith(cardSales: state!.cardSales + amount);
        break;
      case 'paynow':
      case 'paynow qr':
        state = state!.copyWith(payNowSales: state!.payNowSales + amount);
        break;
      case 'on account':
        state = state!.copyWith(onAccountSales: state!.onAccountSales + amount);
        break;
      default:
        state = state!.copyWith(cashSales: state!.cashSales + amount);
    }
  }

  void clearShift() {
    state = null;
  }
}

final currentShiftProvider =
    NotifierProvider<CurrentShiftNotifier, Shift?>(CurrentShiftNotifier.new);
