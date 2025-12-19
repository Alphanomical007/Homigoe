import 'package:universal_io/io.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../checkout/domain/models/transaction.dart';

/// Service for handling receipt generation, sharing, and downloading
class ReceiptService {
  /// Generate receipt as text (for sharing)
  static String generateReceiptText(Transaction transaction) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 2);

    return '''
════════════════════════════════════
       HOMIGOE - PAYMENT RECEIPT
════════════════════════════════════

Receipt ID: ${transaction.id}
Date: ${dateFormat.format(transaction.createdAt)}

SERVICE DETAILS:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Booking: ${transaction.bookingId}
User: ${transaction.userId}

PAYMENT BREAKDOWN:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Subtotal:        ${currencyFormat.format(transaction.amount * 0.82)}
Tax (18%):       ${currencyFormat.format(transaction.amount * 0.18)}
Total Amount:    ${currencyFormat.format(transaction.amount)}

PAYMENT METHOD:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Method: ${transaction.paymentMethod.toString().split('.').last.toUpperCase()}
Status: ${transaction.status.toString().split('.').last.toUpperCase()}

════════════════════════════════════
      Thank you for using Homigoe!
════════════════════════════════════
''';
  }

  /// Share receipt via WhatsApp or other platforms
  static Future<void> shareReceiptViaWhatsApp(Transaction transaction) async {
    try {
      // Add WhatsApp specific formatting
      final whatsappText = '''
🧾 *HOMIGOE PAYMENT RECEIPT*

Receipt ID: `${transaction.id}`
Status: ✅ ${transaction.status.toString().split('.').last.toUpperCase()}

*Booking Details:*
Booking ID: ${transaction.bookingId}

*Amount: ₹${transaction.amount.toStringAsFixed(2)}*

Date: ${DateFormat('dd MMM yyyy').format(transaction.createdAt)}

Thank you for using Homigoe! 🙏
      ''';

      await SharePlus.instance.share(
        ShareParams(text: whatsappText),
      );
    } catch (e) {
      throw Exception('Failed to share receipt: $e');
    }
  }

  /// Share receipt via email
  static Future<void> shareReceiptViaEmail(
    Transaction transaction,
    String email,
  ) async {
    try {
      final receiptText = generateReceiptText(transaction);

      // Create email content
      final emailContent = '''
Hello,

Please find your payment receipt below:

$receiptText

Best regards,
Homigoe Team
      ''';

      // Use share_plus to open email client
      await SharePlus.instance.share(
        ShareParams(text: emailContent),
      );
    } catch (e) {
      throw Exception('Failed to share receipt via email: $e');
    }
  }

  /// Generate receipt as file for download
  static Future<File> generateReceiptFile(Transaction transaction) async {
    try {
      final receiptText = generateReceiptText(transaction);
      
      // Get the documents directory
      final directory = await getApplicationDocumentsDirectory();
      final receiptDir = Directory('${directory.path}/receipts');
      
      // Create receipts directory if it doesn't exist
      if (!await receiptDir.exists()) {
        await receiptDir.create(recursive: true);
      }

      // Create file with unique name
      final fileName = 'receipt_${transaction.id}_${DateTime.now().millisecondsSinceEpoch}.txt';
      final file = File('${receiptDir.path}/$fileName');

      // Write receipt content
      await file.writeAsString(receiptText);

      return file;
    } catch (e) {
      throw Exception('Failed to generate receipt file: $e');
    }
  }

  /// Download receipt to device
  static Future<String> downloadReceipt(Transaction transaction) async {
    try {
      final file = await generateReceiptFile(transaction);
      
      // On Android/iOS, save to downloads
      if (Platform.isAndroid || Platform.isIOS) {
        final downloadsDir = await getDownloadsDirectory();
        if (downloadsDir != null) {
          final fileName = 'receipt_${transaction.id}.txt';
          final downloadFile = File('${downloadsDir.path}/$fileName');
          
          final content = await file.readAsString();
          await downloadFile.writeAsString(content);
          
          return downloadFile.path;
        }
      }

      return file.path;
    } catch (e) {
      throw Exception('Failed to download receipt: $e');
    }
  }

  /// Delete receipt file
  static Future<void> deleteReceiptFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete receipt file: $e');
    }
  }

  /// Calculate tax amount
  static double calculateTax(double amount, {double taxPercentage = 18.0}) {
    return (amount * (taxPercentage / 100)) / (1 + (taxPercentage / 100));
  }

  /// Calculate subtotal before tax
  static double calculateSubtotal(double amount, {double taxPercentage = 18.0}) {
    return amount / (1 + (taxPercentage / 100));
  }

  /// Calculate regional tax based on state/region
  static double calculateRegionalTax(
    double amount,
    String region, {
    Map<String, double>? regionalTaxRates,
  }) {
    final taxRates = regionalTaxRates ?? _getDefaultTaxRates();
    final taxRate = taxRates[region] ?? 18.0; // Default to 18% GST
    
    return (amount * (taxRate / 100)) / (1 + (taxRate / 100));
  }

  /// Get default regional tax rates
  static Map<String, double> _getDefaultTaxRates() {
    return {
      'Delhi': 18.0,
      'Mumbai': 18.0,
      'Bangalore': 18.0,
      'Hyderabad': 18.0,
      'Chennai': 18.0,
      'Kolkata': 18.0,
      'Gujarat': 18.0,
      'Pune': 18.0,
      'Ahmedabad': 18.0,
      'Surat': 18.0,
      'default': 18.0,
    };
  }
}
