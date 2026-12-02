import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/formatters.dart';
import '../../models/servisin_models.dart';
import '../auth/session_controller.dart';
import 'billing_repository.dart';

class BillFormPage extends StatefulWidget {
  final PemesananModel pesanan;
  const BillFormPage({super.key, required this.pesanan});

  @override
  State<BillFormPage> createState() => _BillFormPageState();
}

class _BillFormPageState extends State<BillFormPage> {
  final _ketJasaCtrl = TextEditingController(text: 'Pembersihan & perbaikan unit');
  final _biayaJasaCtrl = TextEditingController(text: '65000');
  final _namaPartCtrl = TextEditingController();
  final _hargaPartCtrl = TextEditingController(text: '0');
  final _repo = BillingRepository();
  bool _saving = false;

  int get _total => (int.tryParse(_biayaJasaCtrl.text) ?? 0) + (int.tryParse(_hargaPartCtrl.text) ?? 0);

  Future<void> _simpan() async {
    setState(() => _saving = true);
    try {
      final uid = context.read<SessionController>().currentUid!;
      final hargaPart = int.tryParse(_hargaPartCtrl.text) ?? 0;
      final parts = _namaPartCtrl.text.trim().isNotEmpty && hargaPart > 0
          ? [{'nama': _namaPartCtrl.text.trim(), 'jumlah': 1, 'harga_satuan': hargaPart}]
          : <JsonMap>[];

    await _repo.simpanTagihan(
    idPemesanan: widget.pesanan.idPemesanan,
    uidTeknisi: uid,
    rincianJasa: _ketJasaCtrl.text,
    biayaJasa: int.tryParse(_biayaJasaCtrl.text) ?? 0,
    rincianSparepart: parts,
    );
    if (mounted) Navigator.pop(context);
    } catch (e) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
    } finally {
    if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat tagihan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Keterangan Jasa', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(controller: _ketJasaCtrl),
            const SizedBox(height: 14),
            const Text('Nominal Biaya Jasa (Rp)', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(controller: _biayaJasaCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {})),
            const SizedBox(height: 14),
            const Text('Nama Suku Cadang (Opsional)', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(controller: _namaPartCtrl, decoration: const InputDecoration(hintText: 'Contoh: Kapasitor AC')),
            const SizedBox(height: 14),
            const Text('Harga Suku Cadang (Rp)', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(controller: _hargaPartCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {})),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total biaya', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(AppFormatters.formatRupiah(_total),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
                ],
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(onPressed: _saving ? null : _simpan, child: Text(_saving ? 'Menyimpan...' : 'Simpan tagihan')),
          ],
        ),
      ),
    );
  }
}