import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/barang.dart';
import '../models/kategori.dart';
import '../services/stok_service.dart';
import 'form_barang_page.dart';

class StokPage extends StatefulWidget {
  const StokPage({super.key});

  @override
  State<StokPage> createState() => _StokPageState();
}

class _StokPageState extends State<StokPage> {
  final _service = StokService();

  List<Kategori> _kategori = [];
  // key = id kategori, value = daftar barang di kategori itu
  Map<int, List<Barang>> _barangPerKategori = {};
  bool _isLoading = true;

  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // silent = true → tidak menampilkan spinner layar penuh, supaya kategori
  // yang sedang dibuka tidak menutup sendiri setiap kali stok ditambah.
  Future<void> _loadData({bool silent = false}) async {
    if (!silent) setState(() => _isLoading = true);

    try {
      final kategori = await _service.getSemuaKategori();
      final barang = await _service.getSemuaBarang();

      final peta = <int, List<Barang>>{};
      for (final b in barang) {
        peta.putIfAbsent(b.kategoriId, () => []).add(b);
      }

      if (!mounted) return;
      setState(() {
        _kategori = kategori;
        _barangPerKategori = peta;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnackBar('Gagal memuat data stok: $e', berhasil: false);
    }
  }

  // ─────────────────────────────────────────
  // AKSI: STOK
  // ─────────────────────────────────────────
  Future<void> _tambahStok(Barang b) async {
    try {
      await _service.tambahStok(b.id!);
      await _loadData(silent: true);
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Gagal menambah stok: $e', berhasil: false);
    }
  }
  Future<void> _kurangStok(Barang b) async {
    try{
      await _service.kurangistok(b.id!);
      await _loadData(silent: true);
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Gagal mengurangi stok: $e', berhasil: false);
    }
  }
  // ─────────────────────────────────────────
  // AKSI: TOMBOL TAMBAH (kategori / barang)
  // ─────────────────────────────────────────
  Future<void> _tampilkanMenuTambah() async {
    final pilihan = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: const Text('Tambah Kategori'),
              onTap: () => Navigator.pop(ctx, 'kategori'),
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Tambah Barang'),
              onTap: () => Navigator.pop(ctx, 'barang'),
            ),
          ],
        ),
      ),
    );

    if (!mounted) return;
    if (pilihan == 'kategori') await _tambahKategori();
    if (pilihan == 'barang') await _tambahBarang();
  }

  bool _namaKategoriSudahAda(String nama, {int? kecualiId}) {
    final target = nama.toLowerCase();
    return _kategori.any(
      (k) => k.id != kecualiId && k.nama.toLowerCase() == target,
    );
  }

  Future<String?> _dialogNamaKategori({
    required String judul,
    String awal = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => _NamaKategoriDialog(judul: judul, awal: awal),
    );
  }

  Future<void> _tambahKategori() async {
    final nama = await _dialogNamaKategori(judul: 'Tambah Kategori');
    if (nama == null || !mounted) return;

    if (_namaKategoriSudahAda(nama)) {
      _showSnackBar('Kategori "$nama" sudah ada', berhasil: false);
      return;
    }

    try {
      await _service.tambahKategori(Kategori(nama: nama));
      await _loadData(silent: true);
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Gagal menambah kategori: $e', berhasil: false);
    }
  }

  Future<void> _ubahKategori(Kategori k) async {
    final nama = await _dialogNamaKategori(
      judul: 'Ubah Nama Kategori',
      awal: k.nama,
    );
    if (nama == null || nama == k.nama || !mounted) return;

    if (_namaKategoriSudahAda(nama, kecualiId: k.id)) {
      _showSnackBar('Kategori "$nama" sudah ada', berhasil: false);
      return;
    }

    try {
      await _service.updateKategori(k.copyWith(nama: nama));
      await _loadData(silent: true);
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Gagal mengubah kategori: $e', berhasil: false);
    }
  }

  Future<void> _hapusKategori(Kategori k) async {
    final jumlah = _barangPerKategori[k.id]?.length ?? 0;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Kategori?'),
        content: Text(
          jumlah == 0
              ? 'Kategori "${k.nama}" akan dihapus.'
              : 'Kategori "${k.nama}" beserta $jumlah barang di dalamnya '
                  'akan dihapus permanen dan tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await _service.hapusKategori(k.id!);
      await _loadData(silent: true);
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Gagal menghapus kategori: $e', berhasil: false);
    }
  }

  Future<void> _tambahBarang({int? kategoriId}) async {
    if (_kategori.isEmpty) {
      _showSnackBar(
        'Buat kategori dulu sebelum menambah barang',
        berhasil: false,
      );
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormBarangPage(
          daftarKategori: _kategori,
          kategoriIdAwal: kategoriId,
        ),
      ),
    );
    if (result == true) _loadData(silent: true);
  }

  Future<void> _editBarang(Barang b) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormBarangPage(
          daftarKategori: _kategori,
          barang: b,
        ),
      ),
    );
    if (result == true) _loadData(silent: true);
  }

  void _showSnackBar(String pesan, {required bool berhasil}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: berhasil ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ─────────────────────────────────────────
  // TAMPILAN
  // ─────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Stok Barang',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tampilkanMenuTambah,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => _loadData(silent: true),
              child: _kategori.isEmpty
                  ? _buildKosong(colorScheme)
                  : ListView.builder(
                      // bawah diberi ruang ekstra agar item terakhir
                      // tidak tertutup tombol Tambah
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                      itemCount: _kategori.length,
                      itemBuilder: (context, index) =>
                          _buildKategori(_kategori[index], colorScheme),
                    ),
            ),
    );
  }

  Widget _buildKosong(ColorScheme colorScheme) {
    return ListView(
      children: [
        const SizedBox(height: 180),
        Center(
          child: Column(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 48,
                color: colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(
                'Belum ada kategori',
                style: TextStyle(color: colorScheme.outline),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap tombol Tambah untuk mulai',
                style: TextStyle(fontSize: 12, color: colorScheme.outline),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKategori(Kategori k, ColorScheme colorScheme) {
    final daftar = _barangPerKategori[k.id] ?? const <Barang>[];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: ExpansionTile(
        key: PageStorageKey<String>('kategori_${k.id}'),
        initiallyExpanded: true,
        // hilangkan garis pemisah bawaan ExpansionTile
        shape: const Border(),
        collapsedShape: const Border(),
        title: Row(
          children: [
            Expanded(
              child: Text(
                k.nama,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Menu kategori',
              onSelected: (aksi) {
                if (aksi == 'barang') _tambahBarang(kategoriId: k.id);
                if (aksi == 'ubah') _ubahKategori(k);
                if (aksi == 'hapus') _hapusKategori(k);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'barang', child: Text('Tambah barang')),
                PopupMenuItem(value: 'ubah', child: Text('Ubah nama')),
                PopupMenuItem(value: 'hapus', child: Text('Hapus')),
              ],
            ),
          ],
        ),
        subtitle: Text('${daftar.length} barang'),
        children: <Widget>[
          if (daftar.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Belum ada barang',
                  style: TextStyle(color: colorScheme.outline),
                ),
              ),
            )
          else
            ...daftar.map(_buildBarang),
        ],
      ),
    );
  }

  String _deskripsiMetodeHarga(Barang barang) {
    switch (barang.metodeHarga) {
      case 'markup':
        return 'Markup ' + barang.nilaiHarga.toString() + '%';
      case 'margin':
        return 'Target margin ' + barang.nilaiHarga.toString() + '%';
      case 'fixed':
        return 'Laba tetap ' + _rupiah.format(barang.nilaiHarga);
      case 'manual':
      default:
        return 'Manual';
    }
  }

  Widget _buildBarang(Barang b) {
    final hppBelumDiisi = b.hpp <= 0;
    final labaPerUnit = b.hargaJual - b.hpp;

    return ListTile(
      onTap: () => _editBarang(b),
      title: Text(
        b.nama,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      isThreeLine: true,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'HPP: ' +
                (hppBelumDiisi ? 'Belum diatur' : _rupiah.format(b.hpp)) +
                '  •  Jual: ' +
                _rupiah.format(b.hargaJual),
          ),
          Text(
            'Estimasi laba/unit: ' +
                (hppBelumDiisi ? 'Belum tersedia' : _rupiah.format(labaPerUnit)) +
                '  •  ' +
                _deskripsiMetodeHarga(b),
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Stok ${b.stok}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: 'Tambah stok',
            icon: const Icon(Icons.add),
            onPressed: () => _tambahStok(b),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: 'Kurangi stok',
            icon: const Icon(Icons.remove),
            onPressed: () => _kurangStok(b),
          ),
        ],
      ),
    );
  }
}

/// Dialog kecil untuk mengisi nama kategori (tambah & ubah nama).
/// Dibuat sebagai widget sendiri agar TextEditingController-nya
/// dibuang dengan aman bersama dialog.
class _NamaKategoriDialog extends StatefulWidget {
  final String judul;
  final String awal;

  const _NamaKategoriDialog({required this.judul, required this.awal});

  @override
  State<_NamaKategoriDialog> createState() => _NamaKategoriDialogState();
}

class _NamaKategoriDialogState extends State<_NamaKategoriDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.awal);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _simpan() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.judul),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Contoh: Rokok',
            border: OutlineInputBorder(),
          ),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return 'Nama kategori tidak boleh kosong';
            }
            return null;
          },
          onFieldSubmitted: (_) => _simpan(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _simpan,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
