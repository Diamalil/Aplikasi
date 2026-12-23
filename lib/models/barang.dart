class Barang {
  final int? id;
  final int kategoriId;
  final String nama;
  final int stok;

  /// Total modal/HPP untuk menghasilkan satu unit barang.
  final double hpp;

  /// Harga jual akhir per unit setelah metode penentuan harga diterapkan.
  final double hargaJual;

  /// Nilai: manual, markup, margin, atau fixed.
  final String metodeHarga;

  /// Persentase markup/margin atau nominal laba tetap per unit.
  final double nilaiHarga;

  /// Alias untuk kompatibilitas dengan kode lama yang membaca [harga].
  double get harga => hargaJual;

  Barang({
    this.id,
    required this.kategoriId,
    required this.nama,
    this.stok = 0,
    this.hpp = 0,
    this.hargaJual = 0,
    this.metodeHarga = 'manual',
    this.nilaiHarga = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'kategori_id': kategoriId,
      'nama': nama,
      'stok': stok,
      'hpp': hpp,
      'harga_jual': hargaJual,
      'metode_harga': metodeHarga,
      'nilai_harga': nilaiHarga,

      // Kolom lama dipertahankan agar database versi sebelumnya tetap kompatibel.
      'harga': hargaJual,
    };
  }

  factory Barang.fromMap(Map<String, dynamic> map) {
    final hargaJual = (map['harga_jual'] ?? map['harga'] ?? 0) as num;
    return Barang(
      id: map['id'] as int?,
      kategoriId: map['kategori_id'] as int,
      nama: map['nama'] as String,
      stok: (map['stok'] as num).toInt(),
      hpp: ((map['hpp'] ?? 0) as num).toDouble(),
      hargaJual: hargaJual.toDouble(),
      metodeHarga: (map['metode_harga'] as String?) ?? 'manual',
      nilaiHarga: ((map['nilai_harga'] ?? 0) as num).toDouble(),
    );
  }

  Barang copyWith({
    int? id,
    int? kategoriId,
    String? nama,
    int? stok,
    double? hpp,
    double? hargaJual,
    String? metodeHarga,
    double? nilaiHarga,
  }) {
    return Barang(
      id: id ?? this.id,
      kategoriId: kategoriId ?? this.kategoriId,
      nama: nama ?? this.nama,
      stok: stok ?? this.stok,
      hpp: hpp ?? this.hpp,
      hargaJual: hargaJual ?? this.hargaJual,
      metodeHarga: metodeHarga ?? this.metodeHarga,
      nilaiHarga: nilaiHarga ?? this.nilaiHarga,
    );
  }

  @override
  String toString() {
    return 'Barang(id: $id, kategoriId: $kategoriId, nama: $nama, '
        'stok: $stok, hpp: $hpp, hargaJual: $hargaJual, '
        'metodeHarga: $metodeHarga, nilaiHarga: $nilaiHarga)';
  }
}
