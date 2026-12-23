import 'package:flutter_test/flutter_test.dart';
import 'package:buku_kas/services/harga_jual_calculator.dart';

void main() {
  group('HargaJualCalculator', () {
    test('manual memakai harga jual yang diisi pengguna', () {
      final hasil = HargaJualCalculator.hitung(
        hpp: 10000,
        metode: HargaJualCalculator.manual,
        nilai: 0,
        hargaManual: 15000,
      );

      expect(hasil, 15000);
    });

    test('markup dihitung dari HPP', () {
      final hasil = HargaJualCalculator.hitung(
        hpp: 10000,
        metode: HargaJualCalculator.markup,
        nilai: 20,
      );

      expect(hasil, 12000);
    });

    test('target margin dihitung dari harga jual akhir', () {
      final hasil = HargaJualCalculator.hitung(
        hpp: 10000,
        metode: HargaJualCalculator.targetMargin,
        nilai: 20,
      );

      expect(hasil, 12500);
    });

    test('laba tetap ditambahkan ke HPP', () {
      final hasil = HargaJualCalculator.hitung(
        hpp: 10000,
        metode: HargaJualCalculator.labaTetap,
        nilai: 2000,
      );

      expect(hasil, 12000);
    });

    test('menolak target margin 100 persen atau lebih', () {
      final hasil = HargaJualCalculator.hitung(
        hpp: 10000,
        metode: HargaJualCalculator.targetMargin,
        nilai: 100,
      );

      expect(hasil, isNull);
    });

    test('menolak laba tetap dalam pecahan rupiah', () {
      final hasil = HargaJualCalculator.hitung(
        hpp: 10000,
        metode: HargaJualCalculator.labaTetap,
        nilai: 1250.5,
      );

      expect(hasil, isNull);
    });

    test('menolak HPP nol dan harga manual yang tidak valid', () {
      final hppNol = HargaJualCalculator.hitung(
        hpp: 0,
        metode: HargaJualCalculator.markup,
        nilai: 20,
      );
      final hargaManualNol = HargaJualCalculator.hitung(
        hpp: 10000,
        metode: HargaJualCalculator.manual,
        nilai: 0,
        hargaManual: 0,
      );

      expect(hppNol, isNull);
      expect(hargaManualNol, isNull);
    });
  });
}
