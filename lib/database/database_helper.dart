import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  // Singleton: hanya boleh ada 1 instance DatabaseHelper di seluruh aplikasi
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  // Private constructor — mencegah pembuatan instance dari luar class
  DatabaseHelper._init();

  // Getter dengan lazy initialization
  // Artinya: database baru dibuka saat pertama kali dibutuhkan, bukan saat app launch
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('buku_kas.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // getDatabasesPath() → lokasi default penyimpanan DB di Android/iOS
    final dbPath = await getDatabasesPath();

    // join() dari package:path → menggabungkan path dengan aman lintas OS
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Dipanggil sekali saat database pertama kali dibuat
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transaksi (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal     TEXT    NOT NULL,
        keterangan  TEXT    NOT NULL,
        jenis       TEXT    NOT NULL,
        nominal     REAL    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE keuntungan (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal     TEXT    NOT NULL,
        keterangan  TEXT    NOT NULL,
        jenis       TEXT    NOT NULL,
        nominal     REAL    NOT NULL
      )
    ''');

    await _buatTabelStok(db);
    await _tambahkanKolomHargaJual(db);
  }

  // Tabel stok dasar. Kolom harga lama tetap dipertahankan untuk kompatibilitas.
  Future _buatTabelStok(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS kategori (
        id    INTEGER PRIMARY KEY AUTOINCREMENT,
        nama  TEXT    NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS barang (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        kategori_id  INTEGER NOT NULL,
        nama         TEXT    NOT NULL,
        stok         INTEGER NOT NULL DEFAULT 0,
        harga        REAL    NOT NULL,
        FOREIGN KEY (kategori_id) REFERENCES kategori (id)
      )
    ''');
  }

  /// Menambahkan struktur harga baru.
  ///
  /// Database lama hanya memiliki kolom harga. Nilai tersebut dipindahkan
  /// ke harga_jual, sedangkan HPP dibuat 0 karena HPP lama memang belum
  /// pernah dicatat. Harga jual lama tidak diubah atau ditebak.
  Future _tambahkanKolomHargaJual(Database db) async {
    await db.execute('''
      ALTER TABLE barang
      ADD COLUMN hpp REAL NOT NULL DEFAULT 0
    ''');

    await db.execute('''
      ALTER TABLE barang
      ADD COLUMN harga_jual REAL NOT NULL DEFAULT 0
    ''');

    await db.execute('''
      ALTER TABLE barang
      ADD COLUMN metode_harga TEXT NOT NULL DEFAULT 'manual'
    ''');

    await db.execute('''
      ALTER TABLE barang
      ADD COLUMN nilai_harga REAL NOT NULL DEFAULT 0
    ''');

    await db.execute('''
      UPDATE barang
      SET harga_jual = harga
      WHERE harga_jual = 0
    ''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE keuntungan (
          id          INTEGER PRIMARY KEY AUTOINCREMENT,
          tanggal     TEXT    NOT NULL,
          keterangan  TEXT    NOT NULL,
          jenis       TEXT    NOT NULL,
          nominal     REAL    NOT NULL
        )
      ''');
    }

    if (oldVersion < 3) {
      await _buatTabelStok(db);
    }

    if (oldVersion < 4) {
      await _tambahkanKolomHargaJual(db);
    }
  }

  Future close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
