import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/data/repositories/repository_providers.dart';
import 'package:pos_system/models/customer.dart';
import 'package:pos_system/models/app_user.dart';

void main() {
  group('Models & Repository Verification', () {
    test('Product repository contains at least 40 hardware products across 8 categories', () async {
      final container = ProviderContainer();
      final repo = container.read(productRepositoryProvider);
      final products = await repo.getProducts();

      // Verify at least 40 products (we created 48)
      expect(products.length, greaterThanOrEqualTo(40));

      // Verify categories
      final categories = await repo.getCategories();
      expect(categories, containsAll([
        'Fasteners',
        'Power Tools',
        'Hand Tools',
        'Plumbing',
        'Electrical',
        'Paint',
        'Safety',
        'Building Materials',
      ]));

      // Verify variants, unit options, and prices
      bool hasMultipleVariants = false;
      bool hasMultipleUnits = false;
      bool hasLowStock = false;
      bool hasZeroStock = false;

      for (final p in products) {
        expect(p.variants, isNotEmpty);
        if (p.variants.length > 1) hasMultipleVariants = true;

        for (final v in p.variants) {
          expect(v.unitOptions, isNotEmpty);
          if (v.unitOptions.length > 1) hasMultipleUnits = true;

          for (final u in v.unitOptions) {
            expect(u.retailPrice, greaterThan(0));
            expect(u.contractorPrice, greaterThan(0));
            expect(u.contractorPrice, lessThanOrEqualTo(u.retailPrice));
          }

          if (v.isLowStock) hasLowStock = true;
          if (v.isOutOfStock) hasZeroStock = true;
        }
      }

      expect(hasMultipleVariants, isTrue);
      expect(hasMultipleUnits, isTrue);
      expect(hasLowStock, isTrue);
      expect(hasZeroStock, isTrue);
    });

    test('Customer repository contains 8 customers including 3 contractors with credit limits and balances', () async {
      final container = ProviderContainer();
      final repo = container.read(customerRepositoryProvider);
      final customers = await repo.getCustomers();

      expect(customers.length, equals(8));

      final contractors = await repo.getContractors();
      expect(contractors.length, equals(3));

      for (final c in contractors) {
        expect(c.type, equals(CustomerType.contractor));
        expect(c.priceTier, equals(PriceTier.contractor));
        expect(c.creditLimit, greaterThan(0));
        expect(c.balance, greaterThan(0));
        expect(c.availableCredit, equals(c.creditLimit - c.balance));
      }
    });

    test('User repository provides Cashier and Manager roles', () async {
      final container = ProviderContainer();
      final repo = container.read(userRepositoryProvider);
      final users = await repo.getUsers();

      expect(users.length, greaterThanOrEqualTo(2));
      expect(users.any((u) => u.role == UserRole.cashier), isTrue);
      expect(users.any((u) => u.role == UserRole.manager), isTrue);
    });
  });
}
