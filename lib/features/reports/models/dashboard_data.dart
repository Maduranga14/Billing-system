import 'package:flutter/material.dart';

enum DateRangePreset {
  today('Today'),
  thisWeek('This Week'),
  thisMonth('This Month'),
  last30Days('Last 30 Days'),
  custom('Custom');

  final String label;
  const DateRangePreset(this.label);
}

enum SalesTrendPeriod {
  hourly('Hourly'),
  daily('Daily');

  final String label;
  const SalesTrendPeriod(this.label);
}

class SalesDataPoint {
  final String label;
  final double amount;
  final int transactions;

  const SalesDataPoint({
    required this.label,
    required this.amount,
    required this.transactions,
  });
}

class CategorySalesData {
  final String categoryName;
  final double amount;
  final double percentage;
  final Color color;

  const CategorySalesData({
    required this.categoryName,
    required this.amount,
    required this.percentage,
    required this.color,
  });
}

class TopProductItem {
  final int rank;
  final String name;
  final String sku;
  final String category;
  final int unitsSold;
  final double revenue;

  const TopProductItem({
    required this.rank,
    required this.name,
    required this.sku,
    required this.category,
    required this.unitsSold,
    required this.revenue,
  });
}

class LowStockAlertItem {
  final String productId;
  final String name;
  final String sku;
  final String category;
  final int currentStock;
  final int minStock;
  final int reorderQuantity;
  final double unitCost;
  final String supplier;

  const LowStockAlertItem({
    required this.productId,
    required this.name,
    required this.sku,
    required this.category,
    required this.currentStock,
    required this.minStock,
    required this.reorderQuantity,
    required this.unitCost,
    required this.supplier,
  });

  bool get isCritical => currentStock <= (minStock * 0.25).ceil();
}

class DashboardTransactionItem {
  final String id;
  final String receiptNo;
  final String time;
  final String customerName;
  final bool isContractor;
  final int itemCount;
  final String itemsSummary;
  final double total;
  final String paymentMethod;
  final bool isSplit;

  const DashboardTransactionItem({
    required this.id,
    required this.receiptNo,
    required this.time,
    required this.customerName,
    required this.isContractor,
    required this.itemCount,
    required this.itemsSummary,
    required this.total,
    required this.paymentMethod,
    this.isSplit = false,
  });
}
