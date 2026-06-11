import 'package:intl/intl.dart';

class IndianFormatter {
  static final _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final _inrFormatWithPaise = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final _dateFormat = DateFormat('d MMM yyyy');    // 15 Aug 2024
  static final _longDateFormat = DateFormat('EEEE, d MMMM yyyy'); // Tuesday, 3 June 2026
  static final _monthYearFormat = DateFormat('MMMM yyyy');        // June 2026

  /// Formats a number as ₹1,23,456 (Indian comma placement)
  static String rupees(num amount) => _inrFormat.format(amount);

  /// Formats with paise: ₹1,23,456.50
  static String rupeesWithPaise(num amount) => _inrFormatWithPaise.format(amount);

  /// "15 Aug 2024"
  static String date(DateTime dt) => _dateFormat.format(dt);

  /// "Tuesday, 3 June 2026"
  static String longDate(DateTime dt) => _longDateFormat.format(dt);

  /// "June 2026"
  static String monthYear(DateTime dt) => _monthYearFormat.format(dt);

  /// Parses common Indian date strings: "15/08/2024", "15-08-2024", "15 Aug 2024"
  static DateTime? parseDate(String raw) {
    final formats = [
      DateFormat('dd/MM/yyyy'),
      DateFormat('dd-MM-yyyy'),
      DateFormat('d MMM yyyy'),
      DateFormat('dd MMM yyyy'),
      DateFormat('d MMMM yyyy'),
    ];
    for (final fmt in formats) {
      try {
        return fmt.parseStrict(raw.trim());
      } catch (_) {}
    }
    return null;
  }

  /// Extracts a rupee amount from OCR text.
  /// Handles: ₹1500, Rs.1,500, INR 1500, 1500.00
  static double? parseAmount(String text) {
    final patterns = [
      RegExp(r'[₹Rs\.INR]+\s*([\d,]+(?:\.\d{1,2})?)'),
      RegExp(r'([\d,]+(?:\.\d{1,2})?)\s*(?:/-|only)', caseSensitive: false),
      RegExp(r'(?:amount|total|paid)[:\s]+([\d,]+(?:\.\d{1,2})?)', caseSensitive: false),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final raw = match.group(1)!.replaceAll(',', '');
        return double.tryParse(raw);
      }
    }
    return null;
  }

  /// Returns a sign-aware prefix: "+ ₹500" for income, "- ₹500" for expense
  static String signedRupees(num amount, {required bool isCredit}) {
    final prefix = isCredit ? '+ ' : '- ';
    return prefix + rupees(amount.abs());
  }
}
