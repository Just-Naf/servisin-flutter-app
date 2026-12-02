import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../core/formatters.dart';
import '../../models/servisin_models.dart';
import '../auth/session_controller.dart';
import 'candidate_finder.dart';
import '../billing/bill_form_page.dart';
import '../billing/bill_detail_page.dart';

class MitraOrderListPage extends StatelessWidget {
  const MitraOrderListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<SessionController>().currentUid ?? '';
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pesanan teknisi', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 14),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('pemesanan').where('id_teknisi', isEqualTo: uid).snapshots(),
                  builder: (context, snap) {
                    if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                    final list = snap.data!.docs.map((d) => PemesananModel.fromDoc(d)).toList();
                    if (list.isEmpty) return const Center(child: Text('Belum ada riwayat pesanan.'));
                    return ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final p = list[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: appCardDecoration(),
                          child: ListTile(
                            title: Text(p.namaKategori, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${p.namaPelanggan} · ${AppFormatters.labelStatusPesanan(p.statusPesanan)}'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => MitraOrderDetailAndStatusPage(orderId: p.idPemesanan))),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MitraOrderDetailAndStatusPage extends StatelessWidget {
  final String orderId;
  const MitraOrderDetailAndStatusPage({super.key, required this.orderId});

  Future<void> _terima(BuildContext context, PemesananModel p) async {
    final s = context.read<SessionController>();
    final db = FirebaseFirestore.instance;
    await db.runTransaction((tx) async {
      final ref = db.collection('pemesanan').doc(p.idPemesanan);
      final snap = await tx.get(ref);
      if (snap.data()!['status_pesanan'] != 'searching') throw Exception('Pesanan sudah tidak tersedia.');
      tx.update(ref, {
        'id_teknisi': s.currentUid,
        'nama_teknisi': s.mitra?.nama ?? 'Mitra',
        'status_pesanan': 'accepted',
        'waktu_diterima': FieldValue.serverTimestamp(),
      });
      tx.update(db.collection('mitra_teknisi').doc(s.currentUid), {'sedang_bertugas': true});
    });
  }

  Future<void> _tolak(BuildContext context, PemesananModel p) async {
    final uid = context.read<SessionController>().currentUid!;
    await FirebaseFirestore.instance.collection('pemesanan').doc(p.idPemesanan).update({
      'id_teknisi_ditawari': null,
      'daftar_ditolak': FieldValue.arrayUnion([uid]),
    });
    await CandidateFinder().tawarkanKeKandidatBerikutnya(orderId: p.idPemesanan);
    if (context.mounted) Navigator.pop(context);
  }

  Future<void> _majukan(BuildContext context, PemesananModel p) async {
    final ref = FirebaseFirestore.instance.collection('pemesanan').doc(p.idPemesanan);
    if (p.statusPesanan == 'accepted') {
      await ref.update({'status_pesanan': 'on_the_way', 'waktu_berangkat': FieldValue.serverTimestamp()});
    } else if (p.statusPesanan == 'on_the_way') {
      await ref.update({'status_pesanan': 'in_progress', 'waktu_mulai': FieldValue.serverTimestamp()});
    } else if (p.statusPesanan == 'in_progress') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => BillFormPage(pesanan: p)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail & status pesanan')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('pemesanan').doc(orderId).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final p = PemesananModel.fromDoc(snap.data!);
          final isTawaran = p.statusPesanan == 'searching';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(p.namaKategori, style: Theme.of(context).textTheme.titleMedium),
                      statusPill(AppFormatters.labelStatusPesanan(p.statusPesanan), bg: AppColors.warningBg, fg: AppColors.warningText),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: appCardDecoration(),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Pelanggan: ${p.namaPelanggan}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Divider(height: 20),
                    Text('Keluhan: ${p.deskripsiKerusakan}'),
                    const Divider(height: 20),
                    Text(isTawaran ? 'Lokasi: Radius <= 10 km (terbuka setelah diterima)' : 'Alamat: ${p.alamatLengkap}'),
                    if (!isTawaran) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        icon: const Icon(Icons.navigation_outlined, color: AppColors.primary),
                        label: const Text('Buka Navigasi Peta'),
                        onPressed: () => launchUrl(
                          Uri.parse('https://www.openstreetmap.org/?mlat=${p.lokasiGps.latitude}&mlon=${p.lokasiGps.longitude}#map=17/${p.lokasiGps.latitude}/${p.lokasiGps.longitude}'),
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                    ],
                  ]),
                ),
                const SizedBox(height: 24),
                if (isTawaran)
                  Row(children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(backgroundColor: AppColors.dangerBg, side: BorderSide.none, minimumSize: const Size(0, 52)),
                        onPressed: () => _tolak(context, p),
                        child: const Text('Tolak', style: TextStyle(color: AppColors.dangerText, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.successText),
                        onPressed: () => _terima(context, p),
                        child: const Text('✓ Terima pesanan'),
                      ),
                    ),
                  ]),
                if (['accepted', 'on_the_way', 'in_progress'].contains(p.statusPesanan))
                  ElevatedButton(
                    onPressed: () => _majukan(context, p),
                    child: Text(p.statusPesanan == 'accepted'
                        ? 'Konfirmasi Berangkat (Menuju Lokasi)'
                        : (p.statusPesanan == 'on_the_way' ? 'Mulai Kerjakan' : 'Selesai & Buat Tagihan')),
                  ),
                if (['waiting_payment', 'completed'].contains(p.statusPesanan))
                  ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BillDetailPage(orderId: p.idPemesanan, isMitra: true))),
                    child: const Text('Lihat detail tagihan'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}