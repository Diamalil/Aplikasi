class Kategori {
  final int? id;
  final String nama;

  Kategori({
    this.id,
    required this.nama,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
    };
  }

  factory Kategori.fromMap(Map<String, dynamic> map) {
    return Kategori(
      id: map['id'] as int?,
      nama: map['nama'] as String,
    );
  }

  Kategori copyWith({
    int? id,
    String? nama,
  }) {
    return Kategori(
      id: id ?? this.id,
      nama: nama ?? this.nama,
    );
  }

  @override
  String toString() => 'Kategori(id: $id, nama: $nama)';
}
