import 'package:intl/intl.dart';

class FormatUtils {
  static String formatDate(DateTime date) {
    return DateFormat('EEE, d MMM').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('EEE, d MMM h:mm a').format(date);
  }

  static String formatTimelineDate(DateTime date) {
    return DateFormat('MMM d • h:mm a').format(date);
  }

  static String formatDetailedDateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, h:mm a').format(date);
  }

  static String formatCurrency(double amount, {String symbol = '₹', int decimalDigits = 0}) {
    final format = NumberFormat.currency(
      locale: 'en_IN',
      symbol: symbol,
      decimalDigits: decimalDigits,
    );
    return format.format(amount);
  }
}
