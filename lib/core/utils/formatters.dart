import 'package:intl/intl.dart';

/// Formatting utilities for currency, numbers, and dates.
class Formatters {
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static final DateFormat _timeFormat = DateFormat('hh:mm:ss a');
  static final DateFormat _dateFormat = DateFormat('EEE, MMM d, yyyy');
  static final DateFormat _shortDateTimeFormat = DateFormat('MMM d, hh:mm a');

  static String currency(double amount) => _currencyFormat.format(amount);

  static String time(DateTime dateTime) => _timeFormat.format(dateTime);

  static String date(DateTime dateTime) => _dateFormat.format(dateTime);

  static String shortDateTime(DateTime dateTime) => _shortDateTimeFormat.format(dateTime);

  static String quantity(double qty, String unit) {
    if (qty == qty.roundToDouble()) {
      return '${qty.toInt()} $unit';
    }
    return '${qty.toStringAsFixed(2)} $unit';
  }
}
