import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(double value, String symbol) {
    final f = NumberFormat('#,##0.00');
    return '$symbol${f.format(value)}';
  }

  static String formatShort(double value, String symbol) {
    if (value >= 1000000) {
      return '$symbol${(value / 1000000).toStringAsFixed(1)}M';
    }
    if (value >= 1000) {
      return '$symbol${(value / 1000).toStringAsFixed(1)}K';
    }
    final f = NumberFormat('#,##0.00');
    return '$symbol${f.format(value)}';
  }

  static String formatPercent(double value) {
    return '${value.toStringAsFixed(1)}%';
  }
}
