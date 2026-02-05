import 'package:intl/intl.dart';

class Helpers {
  // Format Pakistani Rupees
  static String formatCurrency(double amount) {
    return NumberFormat.currency(
      symbol: 'Rs. ',
      decimalDigits: 2,
      locale: 'en_PK',
    ).format(amount);
  }
  
  // Format date
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
  
  static String formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }
  
  // Generate invoice number
  static String generateInvoiceNumber() {
    final now = DateTime.now();
    final dateStr = DateFormat('yyyyMMdd').format(now);
    final random = (DateTime.now().millisecondsSinceEpoch % 10000).toString().padLeft(4, '0');
    return 'INV-$dateStr-$random';
  }
  
  // Calculate total
  static double calculateTotal(double quantity, double rate) {
    return quantity * rate;
  }
  
  // Get business color
  static int getBusinessColor(String businessType) {
    const colors = {
      'wheat': 0xFFFFA726,
      'rice': 0xFF42A5F5,
      'mustard': 0xFFAB47BC,
    };
    return colors[businessType] ?? 0xFF000000;
  }
}