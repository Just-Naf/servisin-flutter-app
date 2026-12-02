import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/formatters.dart';
import '../../core/image_compressor.dart';
import '../../models/servisin_models.dart';
import '../auth/session_controller.dart';
import 'order_repository.dart';
import 'location_picker_page.dart';
import 'order_tracking_page.dart';

class OrderFormPage extends StatefulWidget {
  final KategoriJasaModel? kategoriAwal;
  final MitraTeknisiModel? preferredMitra;
  const OrderFormPage({super.key, this.kategoriAwal, this.preferredMitra});

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  final _deskripsiCtrl = TextEditingController();
  KategoriJasaModel? _selectedKategori;
  GeoPoint _lokasiGps = const GeoPoint(-7.75823, 110.37914);
  String _alamat = 'Jl. Kaliurang Km 5, Sleman, DI Yogyakarta';
  File? _foto;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _selectedKategori = widget.kategoriAwal;
  }

  Future<void> _ambilFoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _foto = File(picked.path));
  }

  Future<void> _bukaPeta() async {
    final res = await Navigator.push<JsonMap>(
    context,
    MaterialPageRoute(builder: (_) => LocationPickerPage(initialPoint: _lokasiGps, initialAddress: _alamat)),
    );
    if (res != null) {
      setState(() {
        _lokasiGps = res['geopoint'] as GeoPoint;
        _alamat = res['alamat'] as String;
      });
    }
  }

  Future<void> _kirimPesanan() async {
    if (_selectedKategori == null || _deskripsiCtrl.text.trim().length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pilih kategori dan isi deskripsi kerusakan minimal 10 karakter.')));
      return;
    }

    final setuju = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Pesanan'),
        content: Text(
          'Kirim pesanan ${_selectedKategori!.namaKategori} dengan estimasi '
              '${AppFormatters.formatRupiah(_selectedKategori!.estimasiMin)} - '
              '${AppFormatters.formatRupiah(_selectedKategori!.estimasiMaks)}?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(100, 42)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, kirim'),
          ),
        ],
      ),
    );
    if (setuju != true || !mounted) return;

    setState(() => _submitting = true);
    try {
      final s = context.read<SessionController>();
      final fotoB64 = _foto != null ? await ImageCompressorHelper.compressToBase64(_foto!, maxKB: 150) : null;
      final orderId = await OrderRepository().buatPesananBaru(
        idPelanggan: s.currentUid!,
        namaPelanggan: s.pelanggan?.nama ?? 'Pelanggan',
        kategori: _selectedKategori!,
        deskripsiKerusakan: _deskripsiCtrl.text,
        lokasiGps: _lokasiGps,
        alamatLengkap: _alamat,
        fotoBase64: fotoB64,
        preferredTeknisiId: widget.preferredMitra?.idTeknisi,
      );
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OrderTrackingPage(orderId: orderId)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat pesanan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ceritakan kerusakannya', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 14),
            const Text('Kategori jasa', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('kategori_jasa').where('aktif', isEqualTo: true).snapshots(),
              builder: (context, snap) {
                final items = snap.hasData ? snap.data!.docs.map((d) => KategoriJasaModel.fromDoc(d)).toList() : <KategoriJasaModel>[];
                if (_selectedKategori == null && items.isNotEmpty) _selectedKategori = items.first;
                return DropdownButtonFormField<String>(
                  value: _selectedKategori?.idKategori,
                  items: items.map((k) => DropdownMenuItem(value: k.idKategori, child: Text(k.namaKategori))).toList(),
                  onChanged: (v) => setState(() => _selectedKategori = items.firstWhere((e) => e.idKategori == v)),
                );
              },
            ),
            const SizedBox(height: 14),
            const Text('Deskripsi kerusakan', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(controller: _deskripsiCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Contoh: AC ruang depan kurang dingin...')),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _ambilFoto,
              icon: const Icon(Icons.camera_alt_outlined),
              label: Text(_foto == null ? 'Unggah Foto Kerusakan (Opsional)' : 'Foto Kerusakan Terlampir ✓'),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: appCardDecoration(),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_alamat, style: const TextStyle(fontSize: 14))),
                  TextButton(onPressed: _bukaPeta, child: const Text('Ubah')),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (_selectedKategori != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                child: Text(
                  'Estimasi biaya: ${AppFormatters.formatRupiah(_selectedKategori!.estimasiMin)} - '
                      '${AppFormatters.formatRupiah(_selectedKategori!.estimasiMaks)} (Bayar tunai di lokasi).',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            const SizedBox(height: 22),
            ElevatedButton(onPressed: _submitting ? null : _kirimPesanan, child: Text(_submitting ? 'Mengirim...' : 'Kirim pesanan')),
          ],
        ),
      ),
    );
  }
}