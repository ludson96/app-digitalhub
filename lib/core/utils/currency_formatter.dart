import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _brlCurrency = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  );

  /// Converte centavos inteiros (ex: 4990) em string monetária formatada (ex: "R$ 49,90")
  static String centsToBRL(int cents) {
    final double value = cents / 100.0;
    return _brlCurrency.format(value);
  }

  /// Converte string digitada pelo usuário em centavos inteiros (ex: "49,90" ou "49.90" -> 4990)
  static int brlToCents(String text) {
    String cleaned = text.replaceAll('R\$', '').replaceAll(' ', '').trim();
    if (cleaned.isEmpty) return 0;

    // Se possui vírgula como separador decimal brasileiro: "1.250,50" ou "49,90"
    if (cleaned.contains(',')) {
      cleaned = cleaned.replaceAll('.', '').replaceAll(',', '.');
    }

    final double? parsed = double.tryParse(cleaned);
    if (parsed == null) return 0;
    return (parsed * 100).round();
  }
}
