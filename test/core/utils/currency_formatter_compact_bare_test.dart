import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter.compactBare', () {
    test('jutaan dengan sampai dua desimal tanpa nol belakang', () {
      expect(CurrencyFormatter.compactBare(12500000), '12,5jt');
      expect(CurrencyFormatter.compactBare(4980000), '4,98jt');
      expect(CurrencyFormatter.compactBare(1000000), '1jt');
      expect(CurrencyFormatter.compactBare(2370000), '2,37jt');
    });

    test('ribuan dibulatkan ke ribuan terdekat', () {
      expect(CurrencyFormatter.compactBare(600000), '600k');
      expect(CurrencyFormatter.compactBare(362111), '362k');
      expect(CurrencyFormatter.compactBare(1000), '1k');
    });

    test('pembulatan yang mencapai batas naik satuan', () {
      expect(CurrencyFormatter.compactBare(999600), '1jt');
      expect(CurrencyFormatter.compactBare(999999999), '1M');
    });

    test('di bawah seribu berupa angka biasa', () {
      expect(CurrencyFormatter.compactBare(500), '500');
      expect(CurrencyFormatter.compactBare(0), '0');
    });

    test('miliaran memakai M', () {
      expect(CurrencyFormatter.compactBare(1500000000), '1,5M');
      expect(CurrencyFormatter.compactBare(2000000000), '2M');
    });

    test('tanpa tanda: nilai negatif jadi absolut', () {
      expect(CurrencyFormatter.compactBare(-4980000), '4,98jt');
    });

    test('compact lama tidak berubah', () {
      expect(CurrencyFormatter.compact(362111), 'Rp 362,1 rb');
      expect(CurrencyFormatter.compact(8000000), 'Rp 8 jt');
    });
  });
}
