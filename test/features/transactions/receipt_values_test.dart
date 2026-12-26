import 'package:coinsole/features/transactions/application/services/receipt_values.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 24);

  group('nominal', () {
    final cases = <String, double?>{
      '21,700': 21700,
      '2.150': 2150,
      'Rp18.000,00': 18000,
      'Rp 18,000.00': 18000,
      'Rp3.500': 3500,
      'RP. 3.500': 3500,
      'IDR 25.000': 25000,
      'Rp25.000,-': 25000,
      'Rp1.250.000': 1250000,
      'Rp3.50O': 3500,
      '1OO.OOO': 100000,
      '500': 500,
      '0': 0,
      'O': null,
      '': null,
      'Rp': null,
      '-500': null,
      '330ML': null,
      '23.12.2026': null,
      '01.336.238.9-054.000': null,
      '1234567890123': null,
    };
    cases.forEach((text, value) {
      test('"$text" -> $value', () => expect(readAmount(text), value));
    });

    test('nominal rupiah ditemukan di tengah kalimat', () {
      expect(findRupiah('Kamu membayar Rp 3.500 ke TOKO 24'), 3500);
      expect(findRupiah('-Rp25.000'), 25000);
      expect(findRupiah('Total 21,700'), isNull);
    });
  });

  group('tanggal', () {
    final cases = <String, DateTime?>{
      '19 Des 2026': DateTime(2026, 12, 19),
      '19 Dec 2026': DateTime(2026, 12, 19),
      'Sabtu, 19 Desember 2026': DateTime(2026, 12, 19),
      '19Desember2026 17:36': DateTime(2026, 12, 19),
      'Tgl. 23-12-2026 19:07:55 V.2026.11.0': DateTime(2026, 12, 23),
      '05/08/2026': DateTime(2026, 8, 5),
      '05/08/26': DateTime(2026, 8, 5),
      '2026-12-01': DateTime(2026, 12, 1),
      'Dec 19, 2026': DateTime(2026, 12, 19),
      '17 Agustus 2026': DateTime(2026, 8, 17),
      '17-Agt-2026': DateTime(2026, 8, 17),
      '1 Mei 2026': DateTime(2026, 5, 1),
      '1 May 2026': DateTime(2026, 5, 1),
      '24 Desember 2026': DateTime(2026, 12, 24),
      '25 Desember 2026': null,
      '29-Feb-2028': null,
      '31 Februari 2026': null,
      '17.36': null,
      '19 Marketing 2026': null,
      '081200000001': null,
      'tanpa tanggal': null,
    };
    cases.forEach((text, value) {
      test('"$text" -> $value', () => expect(findDate(text, today), value));
    });

    test('tanggal masa depan dilewati dan tanggal berikutnya dipakai', () {
      expect(
        findDate('Berlaku 1 Jan 2027, dibayar 19 Des 2026', today),
        DateTime(2026, 12, 19),
      );
    });
  });

  group('huruf O di nama item', () {
    final cases = {
      'TEBS COOL 33OML': 'TEBS COOL 330ML',
      'SABUN 1OOG': 'SABUN 100G',
      'BERAS 1O KG': 'BERAS 1O KG',
      'GULA 5OKG': 'GULA 50KG',
      'KODE 1O5': 'KODE 105',
      'KOPI 16OZ': 'KOPI 16OZ',
      'OREO 5OREO': 'OREO 5OREO',
      'COOL O5': 'COOL O5',
    };
    cases.forEach((text, value) {
      test('"$text" -> "$value"', () => expect(fixZeros(text), value));
    });
  });
}
