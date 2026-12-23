import '../database/database_helper.dart';
import '../models/barang.dart';
import '../models/kategori.dart';

class StokService {
  final dbHelper = DatabaseHelper.instance;

  // ─────────────────────────────────────────
  // KATEGORI
  // ─────────────────────────────────────────
  Future<int> tambahKategori(Kategori kategori) async {
    final db = await dbHelper.database;
    return await db.insert('kategori', kategori.toMap());
  }

  Future<List<Kategori>> getSemuaKategori() async {
    final db = await dbHelper.database;
    final result = await db.query(
      'kategori',
      orderBy: 'nama COLLATE NOCASE ASC',
    );
    return result.map((e) => Kategori.fromMap(e)).toList();
  }

  Future<int> updateKategori(Kategori kategori) async {
    final db = await dbHelper.database;
    return await db.update(
      'kategori',
      kategori.toMap(),
      where: 'id = ?',
      whereArgs: [kategori.id],
    );
  }

  // Hapus kategori BESERTA semua barang di dalamnya, dalam satu transaksi
  // (semua berhasil atau semua dibatalkan). Dilakukan manual karena aplikasi
  // ini tidak mengaktifkan PRAGMA foreign_keys, jadi ON DELETE CASCADE
  // tidak akan bekerja.
  Future<void> hapusKategori(int id) async {
    final db = await dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete('barang', where: 'kategori_id = ?', whereArgs: [id]);
      await txn.delete('kategori', where: 'id = ?', whereArgs: [id]);
    });
  }

  // ─────────────────────────────────────────
  // BARANG
  // ─────────────────────────────────────────
  Future<int> tambahBarang(Barang barang) async {
    final db = await dbHelper.database;
    return await db.insert('barang', barang.toMap());
  }

  Future<List<Barang>> getSemuaBarang() async {
    final db = await dbHelper.database;
    final result = await db.query(
      'barang',
      orderBy: 'nama COLLATE NOCASE ASC',
    );
    return result.map((e) => Barang.fromMap(e)).toList();
  }

  // Kolom stok sengaja tidak disentuh agar proses edit harga tidak
  // mengubah jumlah stok yang sudah dicatat.
  Future<int> updateBarang(Barang barang) async {
    final db = await dbHelper.database;
    return await db.update(
      'barang',
      {
        'kategori_id': barang.kategoriId,
        'nama': barang.nama,
        'hpp': barang.hpp,
        'harga_jual': barang.hargaJual,
        'metode_harga': barang.metodeHarga,
        'nilai_harga': barang.nilaiHarga,
        // Kolom harga lama tetap disinkronkan untuk kompatibilitas data.
        'harga': barang.hargaJual,
      },
      where: 'id = ?',
      whereArgs: [barang.id],
    );
  }

  Future<int> hapusBarang(int id) async {
    final db = await dbHelper.database;
    return await db.delete(
      'barang',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Tambah stok +1. Dihitung langsung di SQL (stok = stok + 1) supaya
  // hasilnya benar walaupun tombol + ditekan berkali-kali dengan cepat.
  Future<int> tambahStok(int id) async {
    final db = await dbHelper.database;
    return await db.rawUpdate(
      'UPDATE barang SET stok = stok + 1 WHERE id = ?',
      [id],
    );
  }
  Future<int> kurangistok(int id) async {
    final db = await dbHelper.database;
    return await db.rawUpdate(
      'UPDATE barang SET stok = stok -1 WHERE id = ? AND stok > 0',
      [id],
    );
  }
}
