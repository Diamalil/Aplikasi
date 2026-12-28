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

    test('harga manual mengikuti Math.round sebelum validasi batas akhir', () {
      final hasil = HargaJualCalculator.hitung(
        hpp: 10000,
        metode: HargaJualCalculator.manual,
        nilai: 0,
        hargaManual: 15000.5,
      );
      final tepatBatas = HargaJualCalculator.hitung(
        hpp: 10000,
        metode: HargaJualCalculator.manual,
        nilai: 0,
        hargaManual: 1000000000000.4,
      );

      expect(hasil, 15001);
      expect(tepatBatas, 1000000000000);
    });

    test('markup desimal dibulatkan ke rupiah terdekat', () {
      final hasil = HargaJualCalculator.hitung(
        hpp: 10001,
        metode: HargaJualCalculator.markup,
        nilai: 12.5,
      );

      expect(hasil, 11251);
    });

    test('target margin nol persen menghasilkan harga sebesar HPP', () {
      final hasil = HargaJualCalculator.hitung(
        hpp: 10000,
        metode: HargaJualCalculator.targetMargin,
        nilai: 0,
      );

      expect(hasil, 10000);
    });

    test('menolak HPP pecahan, metode tidak dikenal, dan harga melewati batas', () {
      final hppPecahan = HargaJualCalculator.hitung(
        hpp: 10000.5,
        metode: HargaJualCalculator.markup,
        nilai: 10,
      );
      final metodeTidakDikenal = HargaJualCalculator.hitung(
        hpp: 10000,
        metode: 'unknown',
        nilai: 10,
      );
      final hargaMelewatiBatas = HargaJualCalculator.hitung(
        hpp: 1000000000000,
        metode: HargaJualCalculator.markup,
        nilai: 1,
      );

      expect(hppPecahan, isNull);
      expect(metodeTidakDikenal, isNull);
      expect(hargaMelewatiBatas, isNull);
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
