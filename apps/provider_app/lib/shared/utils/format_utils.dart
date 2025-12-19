import 'package:intl/intl.dart';

class FormatUtils {
  static String formatDate(DateTime date) {
    return DateFormat('d MMM y').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  static String formatCurrency(double amount, {String symbol = '₹', int decimalDigits = 2}) {
    final format = NumberFormat.currency(
      locale: 'en_IN',
      symbol: symbol,
      decimalDigits: decimalDigits,
    );
    return format.format(amount);
  }

  static String formatCompactCurrency(double amount) {
    if (amount >= 100000) {
      final double inLakhs = amount / 100000;
      return '₹${inLakhs.toStringAsFixed(inLakhs >= 10 ? 0 : 1)}L';
    }
    if (amount >= 1000) {
      final double inThousands = amount / 1000;
      return '₹${inThousands.toStringAsFixed(inThousands >= 10 ? 0 : 1)}K';
    }
    return formatCurrency(amount, decimalDigits: amount == amount.roundToDouble() ? 0 : 2);
  }
}
