import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_system/features/reports/models/dashboard_data.dart';
import 'package:pos_system/features/reports/models/dashboard_mock_data.dart';

// Date Range Selection
class DateRangePresetNotifier extends Notifier<DateRangePreset> {
  @override
  DateRangePreset build() => DateRangePreset.today;

  void selectPreset(DateRangePreset preset) => state = preset;
}

final dateRangePresetProvider =
    NotifierProvider<DateRangePresetNotifier, DateRangePreset>(DateRangePresetNotifier.new);

class CustomDateRangeNotifier extends Notifier<DateTimeRange?> {
  @override
  DateTimeRange? build() => null;

  void setCustomRange(DateTimeRange range) => state = range;
  void clear() => state = null;
}

final customDateRangeProvider =
    NotifierProvider<CustomDateRangeNotifier, DateTimeRange?>(CustomDateRangeNotifier.new);

// Sales Trend Toggle
class SalesTrendPeriodNotifier extends Notifier<SalesTrendPeriod> {
  @override
  SalesTrendPeriod build() => SalesTrendPeriod.hourly;

  void setPeriod(SalesTrendPeriod period) => state = period;
  void toggle() {
    state = state == SalesTrendPeriod.hourly ? SalesTrendPeriod.daily : SalesTrendPeriod.hourly;
  }
}

final salesTrendPeriodProvider =
    NotifierProvider<SalesTrendPeriodNotifier, SalesTrendPeriod>(SalesTrendPeriodNotifier.new);

// Hourly & Daily Sales Trend Data
final hourlySalesTrendProvider = Provider<List<SalesDataPoint>>((ref) {
  return kMockHourlySalesTrend;
});

final dailySalesTrendProvider = Provider<List<SalesDataPoint>>((ref) {
  return kMockDailySalesTrend;
});

final currentSalesTrendProvider = Provider<List<SalesDataPoint>>((ref) {
  final period = ref.watch(salesTrendPeriodProvider);
  return period == SalesTrendPeriod.hourly
      ? ref.watch(hourlySalesTrendProvider)
      : ref.watch(dailySalesTrendProvider);
});

// Category Donut Data
final categorySalesDataProvider = Provider<List<CategorySalesData>>((ref) {
  return kMockCategorySalesData;
});

// Top 10 Products
final topProductsDataProvider = Provider<List<TopProductItem>>((ref) {
  return kMockTopProducts;
});

// Low Stock Alerts Notifier
class LowStockAlertsNotifier extends Notifier<List<LowStockAlertItem>> {
  @override
  List<LowStockAlertItem> build() {
    return kMockLowStockAlerts;
  }

  void markOrdered(String sku) {
    // Keep item in list but could be flagged or tracked
  }
}

final lowStockAlertsProvider =
    NotifierProvider<LowStockAlertsNotifier, List<LowStockAlertItem>>(LowStockAlertsNotifier.new);

// Created Purchase Orders in Memory
class CreatedPurchaseOrdersNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => [];

  void addPo(String poNumber) {
    state = [...state, poNumber];
  }
}

final createdPurchaseOrdersProvider =
    NotifierProvider<CreatedPurchaseOrdersNotifier, List<String>>(CreatedPurchaseOrdersNotifier.new);

// Recent Transactions Data
final recentTransactionsProvider = Provider<List<DashboardTransactionItem>>((ref) {
  return kMockRecentTransactions;
});
