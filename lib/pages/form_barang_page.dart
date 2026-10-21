import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/barang.dart';
import '../models/kategori.dart';
import '../services/stok_service.dart';

/// Form untuk menambah DAN mengedit barang.
/// - [barang] == null  → mode tambah
/// - [barang] != null  → mode edit (ada tombol hapus di AppBar)
///
/// Stok sengaja TIDAK ada di form ini: stok dimulai dari 0 dan hanya
/// ditambah lewat tombol + di halaman Stok.
///
/// [daftarKategori] harus berisi minimal 1 kategori (dicek oleh pemanggil).
/// Mengirim `true` lewat Navigator.pop jika data berubah (simpan / hapus).
class FormBarangPage extends StatefulWidget {
  final List<Kategori> daftarKategori;
  final Barang? barang;
  final int? kategoriIdAwal;

  const FormBarangPage({
    super.key,
    required this.daftarKategori,
    this.barang,
    this.kategoriIdAwal,
  });

  @override
  State<FormBarangPage> createState() => _FormBarangPageState();
}

class _FormBarangPageState extends State<FormBarangPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = StokService();
  late final TextEditingController _namaController;
  late final TextEditingController _hargaController;
  late int _kategoriId;
  bool _isLoading = false;

  bool get _modeEdit => widget.barang != null;

  @override
  void initState() {
    super.initState();
    final b = widget.barang;
    _namaController = TextEditingController(text: b?.nama ?? '');
    _hargaController = TextEditingController(
      text: b == null ? '' : b.harga.toStringAsFixed(0),
    );

    // Pilih kategori awal; kalau id-nya tidak ada di daftar, pakai yang pertama
    final awal = b?.kategoriId ?? widget.kategoriIdAwal;
    final idTersedia = widget.daftarKategori.map((k) => k.id).toList();
    _kategoriId = (awal != null && idTersedia.contains(awal))
        ? awal
        : widget.daftarKategori.first.id!;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final nama = _namaController.text.trim();
      final harga = double.parse(_hargaController.text.trim());

      if (_modeEdit) {
        await _service.updateBarang(
          widget.barang!.copyWith(
            kategoriId: _kategoriId,
            nama: nama,
            harga: harga,
          ),
        );
      } else {
        await _service.tambahBarang(
          Barang(kategoriId: _kategoriId, nama: nama, harga: harga),
        );
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan barang: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _hapus() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Barang?'),
        content: Text(
          '"${widget.barang!.nama}" akan dihapus permanen '
          'dan tidak bisa dikembalikan.',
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
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      await _service.hapusBarang(widget.barang!.id!);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus barang: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _modeEdit ? 'Edit Barang' : 'Tambah Barang',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_modeEdit)
            IconButton(
              tooltip: 'Hapus barang',
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: _isLoading ? null : _hapus,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── FIELD KATEGORI ────────────────────────
            _buildLabel('Kategori'),
            const SizedBox(height: 8),
            InputDecorator(
              decoration: _inputDecoration(''),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  isExpanded: true,
                  isDense: true,
                  value: _kategoriId,
                  items: widget.daftarKategori
                      .map(
                        (k) => DropdownMenuItem<int>(
                          value: k.id!,
                          child: Text(k.nama),
                        ),
                      )
                      .toList(),
                  onChanged: _isLoading
                      ? null
                      : (val) {
                          if (val != null) setState(() => _kategoriId = val);
                        },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── FIELD NAMA BARANG ─────────────────────
            _buildLabel('Nama Barang'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _namaController,
              decoration: _inputDecoration('Contoh:-'),
              textCapitalization: TextCapitalization.words,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Nama barang tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // ── FIELD HARGA ───────────────────────────
            _buildLabel('Harga'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _hargaController,
              decoration: _inputDecoration('Contoh: -').copyWith(
                prefixText: 'Rp ',
              ),
              keyboardType: TextInputType.number,
              // Hanya angka: menghindari kerancuan titik/koma
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Harga tidak boleh kosong';
                }
                final angka = double.tryParse(val.trim());
                if (angka == null || angka <= 0) {
                  return 'Harga harus lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),

            // ── TOMBOL SIMPAN ─────────────────────────
            FilledButton.icon(
              onPressed: _isLoading ? null : _simpan,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _isLoading ? 'Menyimpan...' : 'Simpan Barang',
                style: const TextStyle(fontSize: 16),
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
    );
  }
}
