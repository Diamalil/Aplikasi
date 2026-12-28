/// Perhitungan harga jual yang mengikuti aturan FeeKu Web.
class HargaJualCalculator {
  static const String manual = 'manual';
  static const String markup = 'markup';
  static const String targetMargin = 'margin';
  static const String labaTetap = 'fixed';

  static const double batasRupiah = 1000000000000;
  static const double batasNilaiMetode = 1000000000;

  /// Menghasilkan harga jual rupiah bulat, atau null jika input belum valid.
  ///
  /// Rumus:
  /// - manual: harga jual diisi langsung.
  /// - markup: HPP * (1 + markup / 100).
  /// - margin: HPP / (1 - target margin / 100).
  /// - fixed: HPP + laba tetap per unit.
  static double? hitung({
    required double hpp,
    required String metode,
    required double nilai,
    double? hargaManual,
  }) {
    if (!hpp.isFinite || hpp <= 0 || hpp > batasRupiah ||
        hpp != hpp.roundToDouble()) {
      return null;
    }

    if (!nilai.isFinite || nilai < 0 || nilai > batasNilaiMetode) {
      return null;
    }

    double harga;
    switch (metode) {
      case manual:
        if (hargaManual == null || !hargaManual.isFinite) {
          return null;
        }
        // FeeKu Web melakukan Math.round terlebih dahulu, baru memvalidasi
        // hasil akhirnya. Form aplikasi tetap membatasi input rupiah bulat.
        harga = hargaManual;
        break;
      case markup:
        harga = hpp * (1 + nilai / 100);
        break;
      case targetMargin:
        if (nilai >= 100) return null;
        harga = hpp / (1 - nilai / 100);
        break;
      case labaTetap:
        if (nilai != nilai.roundToDouble()) return null;
        harga = hpp + nilai;
        break;
      default:
        return null;
    }

    if (!harga.isFinite) return null;
    final hasil = harga.roundToDouble();
    if (hasil <= 0 || hasil > batasRupiah) return null;
    return hasil;
  }

  static String namaMetode(String metode) {
    switch (metode) {
      case markup:
        return 'Markup';
      case targetMargin:
        return 'Target margin';
      case labaTetap:
        return 'Laba tetap';
      case manual:
      default:
        return 'Manual';
    }
  }
}
