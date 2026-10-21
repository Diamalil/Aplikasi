class Barang {
  final int? id;
  final int kategoriId;
  final String nama;
  final int stok;
  final double harga;

  Barang({
    this.id,
    required this.kategoriId,
    required this.nama,
    this.stok = 0, // barang baru selalu mulai dari 0, ditambah lewat tombol +
    required this.harga,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'kategori_id': kategoriId,
      'nama': nama,
      'stok': stok,
      'harga': harga,
    };
  }

  factory Barang.fromMap(Map<String, dynamic> map) {
    return Barang(
      id: map['id'] as int?,
      kategoriId: map['kategori_id'] as int,
      nama: map['nama'] as String,
      stok: map['stok'] as int,
      harga: (map['harga'] as num).toDouble(),
    );
  }

  Barang copyWith({
    int? id,
    int? kategoriId,
    String? nama,
    int? stok,
    double? harga,
  }) {
    return Barang(
      id: id ?? this.id,
      kategoriId: kategoriId ?? this.kategoriId,
      nama: nama ?? this.nama,
      stok: stok ?? this.stok,
      harga: harga ?? this.harga,
    );
  }

  @override
  String toString() {
    return 'Barang(id: $id, kategoriId: $kategoriId, nama: $nama, '
        'stok: $stok, harga: $harga)';
  }
}
