import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final _format = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  );

  static final _noSymbol = NumberFormat('#,##0.00', 'pt_BR');

  /// Formats an amount in cents to a currency string.
  /// Example: 15050 -> "R$ 150,50"
  static String format(int cents) {
    return _format.format(cents / 100);
  }

  /// Formats an amount in cents without the currency symbol.
  /// Example: 15050 -> "150,50"
  static String formatWithoutSymbol(int cents) {
    return _noSymbol.format(cents / 100);
  }

  /// Parses a user-entered string to cents.
  /// Accepts both "150.50" and "150,50" formats.
  /// Returns null if the input is invalid.
  static int? tryParseToCents(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('-')) return null;
    final cleaned = trimmed.replaceAll(RegExp(r'[^\d.,]'), '');
    if (cleaned.isEmpty) return null;
    final normalized = cleaned.replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed < 0) return null;
    return (parsed * 100).round();
  }
}

