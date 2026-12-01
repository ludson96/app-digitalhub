import 'package:flutter_test/flutter_test.dart';
import 'package:app_digitalhub/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter', () {
    test('deve formatar centavos inteiros para moeda brasileira (BRL)', () {
      expect(CurrencyFormatter.centsToBRL(4990), contains('49,90'));
      expect(CurrencyFormatter.centsToBRL(100), contains('1,00'));
      expect(CurrencyFormatter.centsToBRL(0), contains('0,00'));
    });

    test('deve converter string BRL para centavos inteiros', () {
      expect(CurrencyFormatter.brlToCents('49,90'), equals(4990));
      expect(CurrencyFormatter.brlToCents('R\$ 49,90'), equals(4990));
      expect(CurrencyFormatter.brlToCents('100.50'), equals(10050));
      expect(CurrencyFormatter.brlToCents('1.250,00'), equals(125000));
    });
  });
}
