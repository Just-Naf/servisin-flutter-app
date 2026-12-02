import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/formatters.dart';
import '../../models/servisin_models.dart';
import '../auth/session_controller.dart';
import 'billing_repository.dart';

class BillDetailPage extends StatelessWidget {
  final String orderId;
  final bool isMitra;
  const BillDetailPage({super.key, required this.orderId, required this.isMitra});

  @override
  Widget build(BuildContext context) {
    final repo = BillingRepository();
    return Scaffold(
      appBar: AppBar(title: Text(isMitra ? 'Detail tagihan' : 'Tagihan')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('tagihan').doc(orderId).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          if (!snap.data!.exists) return const Center(child: Text('Menunggu teknisi membuat tagihan...'));

          final d = snap.data!.data() as Map<String, dynamic>;
          final isLunas = d['status_pembayaran'] == 'Lunas';
          final parts = List<JsonMap>.from(d['rincian_sparepart'] ?? []);
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total biaya', style: TextStyle(color: Colors.white70)),
                          statusPill(
                            d['status_pembayaran'] ?? 'Belum Lunas',
                            bg: isLunas ? AppColors.successBg : AppColors.warningBg,
                            fg: isLunas ? AppColors.successText : AppColors.warningText,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(AppFormatters.formatRupiah(d['total_biaya'] ?? 0),
                          style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: appCardDecoration(),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Jasa', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('${d['rincian_jasa']} · ${AppFormatters.formatRupiah(d['biaya_jasa'] ?? 0)}'),
                    const Divider(height: 20),
                    const Text('Suku cadang', style: TextStyle(fontWeight: FontWeight.bold)),
                    if (parts.isEmpty) const Text('Tidak ada penggantian suku cadang')
                    else ...parts.map((pt) => Text('${pt['nama']} · ${AppFormatters.formatRupiah(pt['harga_satuan'])}')),
                    const Divider(height: 20),
                    const Text('Metode Pembayaran: Tunai (Dibayar langsung ke teknisi)', style: TextStyle(fontSize: 14)),
                  ]),
                ),
                const Spacer(),
                if (isMitra && !isLunas)
                  ElevatedButton(
                    onPressed: () async {
                      final uid = context.read<SessionController>().currentUid!;
                      await repo.tandaiLunas(idPemesanan: orderId, uidTeknisi: uid);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('✓ Tandai lunas'),
                  ),
                if (!isMitra && !isLunas && d['dibayar_pelanggan'] != true)
                  ElevatedButton(
                    onPressed: () async {
                      await repo.tandaiDibayar(orderId);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Konfirmasi terkirim. Menunggu teknisi menandai lunas.')));
                      }
                    },
                    child: const Text('Saya sudah membayar tunai'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}