import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/barang.dart';
import '../models/kategori.dart';
import '../services/harga_jual_calculator.dart';
import '../services/stok_service.dart';

/// Form tambah/edit barang dengan metode harga jual yang sama seperti Web FeeKu.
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
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  late final TextEditingController _namaController;
  late final TextEditingController _hppController;
  late final TextEditingController _nilaiHargaController;
  late final TextEditingController _hargaJualController;
  late int _kategoriId;
  late String _metodeHarga;
  bool _isLoading = false;

  bool get _modeEdit => widget.barang != null;
  bool get _metodeManual => _metodeHarga == HargaJualCalculator.manual;

  double? get _hargaJualTerhitung {
    return HargaJualCalculator.hitung(
      hpp: double.tryParse(_hppController.text.trim()) ?? 0,
      metode: _metodeHarga,
      nilai: _metodeManual
          ? 0
          : (double.tryParse(_nilaiHargaController.text.trim()) ?? -1),
      hargaManual: _metodeManual
          ? double.tryParse(_hargaJualController.text.trim())
          : null,
    );
  }

  double? get _hppTerisi => double.tryParse(_hppController.text.trim());

  @override
  void initState() {
    super.initState();
    final b = widget.barang;
    _namaController = TextEditingController(text: b?.nama ?? '');
    _hppController = TextEditingController(
      text: b == null || b.hpp <= 0 ? '' : b.hpp.toStringAsFixed(0),
    );
    _nilaiHargaController = TextEditingController(
      text: b == null || b.nilaiHarga == 0
          ? ''
          : (b.metodeHarga == HargaJualCalculator.labaTetap
              ? b.nilaiHarga.toStringAsFixed(0)
              : b.nilaiHarga.toString()),
    );
    _hargaJualController = TextEditingController(
      text: b == null || b.hargaJual <= 0
          ? ''
          : b.hargaJual.toStringAsFixed(0),
    );
    _metodeHarga = b?.metodeHarga ?? HargaJualCalculator.manual;

    final awal = b?.kategoriId ?? widget.kategoriIdAwal;
    final idTersedia = widget.daftarKategori.map((k) => k.id).toList();
    _kategoriId = (awal != null && idTersedia.contains(awal))
        ? awal
        : widget.daftarKategori.first.id!;

    _hppController.addListener(_onPricingInputChanged);
    _nilaiHargaController.addListener(_onPricingInputChanged);
    _hargaJualController.addListener(_onPricingInputChanged);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hppController.dispose();
    _nilaiHargaController.dispose();
    _hargaJualController.dispose();
    super.dispose();
  }

  void _onPricingInputChanged() {
    if (mounted) setState(() {});
  }

  String get _labelNilaiMetode {
    switch (_metodeHarga) {
      case HargaJualCalculator.markup:
        return 'Markup (%)';
      case HargaJualCalculator.targetMargin:
        return 'Target margin (%)';
      case HargaJualCalculator.labaTetap:
        return 'Laba tetap per unit (Rp)';
      default:
        return 'Nilai metode';
    }
  }

  String get _petunjukMetode {
    switch (_metodeHarga) {
      case HargaJualCalculator.markup:
        return 'Persentase markup dihitung dari HPP. Contoh: HPP Rp10.000 dengan markup 20% menghasilkan harga jual Rp12.000.';
      case HargaJualCalculator.targetMargin:
        return 'Margin adalah persentase laba terhadap harga jual akhir, bukan terhadap HPP. Nilainya harus kurang dari 100%.';
      case HargaJualCalculator.labaTetap:
        return 'Harga jual dihitung dari HPP ditambah nominal laba yang diinginkan untuk setiap unit.';
      default:
        return 'Tentukan sendiri harga jual per unit. HPP tetap dicatat untuk melihat estimasi laba kotor.';
    }
  }

  String get _placeholderNilai {
    return _metodeHarga == HargaJualCalculator.labaTetap
        ? 'Contoh: 2200'
        : 'Contoh: 20';
  }

  String? _validasiHpp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'HPP/modal per unit wajib diisi';
    }
    final angka = double.tryParse(value.trim());
    if (angka == null || !angka.isFinite || angka <= 0) {
      return 'HPP harus lebih dari 0';
    }
    if (angka != angka.roundToDouble() ||
        angka > HargaJualCalculator.batasRupiah) {
      return 'HPP harus berupa rupiah bulat yang valid';
    }
    return null;
  }

  String? _validasiHargaManual(String? value) {
    if (!_metodeManual) return null;
    if (value == null || value.trim().isEmpty) {
      return 'Harga jual wajib diisi untuk metode manual';
    }
    final angka = double.tryParse(value.trim());
    if (angka == null ||
        !angka.isFinite ||
        angka <= 0 ||
        angka != angka.roundToDouble() ||
        angka > HargaJualCalculator.batasRupiah) {
      return 'Harga jual harus berupa rupiah bulat dan lebih dari 0';
    }
    return null;
  }

  String? _validasiNilaiMetode(String? value) {
    if (_metodeManual) return null;
    if (value == null || value.trim().isEmpty) {
      return 'Nilai metode wajib diisi';
    }
    final angka = double.tryParse(value.trim());
    if (angka == null ||
        !angka.isFinite ||
        angka < 0 ||
        angka > HargaJualCalculator.batasNilaiMetode) {
      return 'Nilai metode tidak valid';
    }
    if (_metodeHarga == HargaJualCalculator.targetMargin && angka >= 100) {
      return 'Target margin harus kurang dari 100%';
    }
    if (_metodeHarga == HargaJualCalculator.labaTetap &&
        angka != angka.roundToDouble()) {
      return 'Laba tetap harus berupa nominal rupiah bulat';
    }
    return null;
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final nama = _namaController.text.trim();
      final hpp = double.parse(_hppController.text.trim());
      final nilaiHarga = _metodeManual
          ? 0.0
          : double.parse(_nilaiHargaController.text.trim());
      final hargaManual = _metodeManual
          ? double.parse(_hargaJualController.text.trim())
          : null;
      final hargaJual = HargaJualCalculator.hitung(
        hpp: hpp,
        metode: _metodeHarga,
        nilai: nilaiHarga,
        hargaManual: hargaManual,
      );

      if (hargaJual == null) {
        throw Exception('Periksa kembali HPP dan nilai penentuan harga jual.');
      }

      final barang = Barang(
        id: widget.barang?.id,
        kategoriId: _kategoriId,
        nama: nama,
        stok: widget.barang?.stok ?? 0,
        hpp: hpp,
        hargaJual: hargaJual,
        metodeHarga: _metodeHarga,
        nilaiHarga: nilaiHarga,
      );

      if (_modeEdit) {
        await _service.updateBarang(barang);
      } else {
        await _service.tambahBarang(barang);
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
          '"' + widget.barang!.nama + '" akan dihapus permanen '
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

    if (konfirmasi != true || !mounted) return;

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
    final hargaJual = _hargaJualTerhitung;
    final hpp = _hppTerisi;
    final laba = hargaJual != null && hpp != null ? hargaJual - hpp : null;
    final barangLamaBelumAdaHpp =
        _modeEdit && (widget.barang?.hpp ?? 0) <= 0;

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

            _buildLabel('Nama Barang'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _namaController,
              decoration: _inputDecoration('Contoh: Kopi susu'),
              textCapitalization: TextCapitalization.words,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Nama barang tidak boleh kosong';
                }
                if (val.trim().length > 100) {
                  return 'Nama barang maksimal 100 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            _buildLabel('Total HPP / modal per unit'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _hppController,
              decoration: _inputDecoration('Contoh: 9800').copyWith(
                prefixText: 'Rp ',
                helperText:
                    'Total modal untuk menghasilkan 1 unit, termasuk bahan, kemasan, dan biaya langsung lainnya.',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: _validasiHpp,
            ),

            if (barangLamaBelumAdaHpp) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.amber.withValues(alpha: 0.5),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Barang ini berasal dari versi lama. Harga jual lamanya dipertahankan, tetapi HPP belum pernah dicatat. Isi HPP untuk melanjutkan.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),

            _buildLabel('Metode penentuan harga jual'),
            const SizedBox(height: 8),
            InputDecorator(
              decoration: _inputDecoration(''),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _metodeHarga,
                  items: const [
                    DropdownMenuItem(
                      value: HargaJualCalculator.manual,
                      child: Text('Harga jual manual'),
                    ),
                    DropdownMenuItem(
                      value: HargaJualCalculator.markup,
                      child: Text('Markup dari HPP (%)'),
                    ),
                    DropdownMenuItem(
                      value: HargaJualCalculator.targetMargin,
                      child: Text('Target margin dari harga jual (%)'),
                    ),
                    DropdownMenuItem(
                      value: HargaJualCalculator.labaTetap,
                      child: Text('Tambahkan laba tetap per unit (Rp)'),
                    ),
                  ],
                  onChanged: _isLoading
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _metodeHarga = value);
                          }
                        },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _petunjukMetode,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),

            if (!_metodeManual) ...[
              const SizedBox(height: 20),
              _buildLabel(_labelNilaiMetode),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nilaiHargaController,
                decoration: _inputDecoration(_placeholderNilai),
                keyboardType: TextInputType.numberWithOptions(
                  decimal: _metodeHarga != HargaJualCalculator.labaTetap,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                validator: _validasiNilaiMetode,
              ),
            ],

            if (_metodeManual) ...[
              const SizedBox(height: 20),
              _buildLabel('Harga jual per unit'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _hargaJualController,
                decoration: _inputDecoration('Contoh: 12000').copyWith(
                  prefixText: 'Rp ',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: _validasiHargaManual,
              ),
            ],

            const SizedBox(height: 20),
            _buildPreview(hargaJual: hargaJual, laba: laba),
            const SizedBox(height: 28),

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

  Widget _buildPreview({required double? hargaJual, required double? laba}) {
    final colorScheme = Theme.of(context).colorScheme;
    final hargaLabel =
        hargaJual == null ? 'Lengkapi input' : _rupiah.format(hargaJual);
    final labaLabel = laba == null ? '—' : _rupiah.format(laba);
    final warnaLaba = laba == null
        ? null
        : laba >= 0
            ? Colors.green.shade700
            : Colors.red.shade700;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pratinjau penentuan harga',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _buildBarisPreview(
            'Harga jual hasil perhitungan',
            hargaLabel,
            isUtama: true,
          ),
          const Divider(height: 20),
          _buildBarisPreview(
            'Estimasi laba kotor per unit',
            labaLabel,
            warna: warnaLaba,
          ),
        ],
      ),
    );
  }

  Widget _buildBarisPreview(
    String label,
    String nilai, {
    bool isUtama = false,
    Color? warna,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isUtama ? 13 : 12,
              fontWeight: isUtama ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            nilai,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: warna,
              fontSize: isUtama ? 15 : 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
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
