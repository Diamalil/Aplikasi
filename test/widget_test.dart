import 'package:flutter_test/flutter_test.dart';
import 'package:buku_kas/models/barang.dart';

void main() {
  test('data barang lama tetap terbaca sebagai harga jual manual', () {
    final barang = Barang.fromMap({
      'id': 1,
      'kategori_id': 2,
      'nama': 'Produk lama',
      'stok': 4,
      'harga': 15000,
    });

    expect(barang.hargaJual, 15000);
    expect(barang.hpp, 0);
    expect(barang.metodeHarga, 'manual');
    expect(barang.nilaiHarga, 0);
  });

  test('model menyimpan HPP, harga jual, dan metode baru', () {
    final barang = Barang(
      kategoriId: 2,
      nama: 'Produk baru',
      hpp: 10000,
      hargaJual: 12500,
      metodeHarga: 'margin',
      nilaiHarga: 20,
    );

    final map = barang.toMap();

    expect(map['hpp'], 10000);
    expect(map['harga_jual'], 12500);
    expect(map['metode_harga'], 'margin');
    expect(map['nilai_harga'], 20);
    expect(map['harga'], 12500);
  });
}
