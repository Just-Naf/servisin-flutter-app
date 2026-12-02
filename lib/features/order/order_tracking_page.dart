import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme.dart';
import '../../core/formatters.dart';
import '../../models/servisin_models.dart';
import 'order_repository.dart';
import '../billing/bill_detail_page.dart';
import '../review/review_page.dart';

class OrderTrackingPage extends StatelessWidget {
  final String orderId;
  const OrderTrackingPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail pesanan')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('pemesanan').doc(orderId).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final p = PemesananModel.fromDoc(snap.data!);
          final canCancel = ['searching', 'unmatched', 'accepted', 'on_the_way'].contains(p.statusPesanan);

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
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.namaKategori, style: Theme.of(context).textTheme.titleMedium),
                        Text('#${p.idPemesanan.substring(0, 6).toUpperCase()}',
                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                      ]),
                      statusPill(AppFormatters.labelStatusPesanan(p.statusPesanan), bg: AppColors.surface, fg: AppColors.primary),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _stepper(p.statusPesanan),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: appCardDecoration(),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Teknisi: ${p.namaTeknisi ?? "Sedang mencarikan teknisi terdekat..."}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Divider(height: 20),
                    Text('Keluhan: ${p.deskripsiKerusakan}'),
                    const Divider(height: 20),
                    Text('Lokasi: ${p.alamatLengkap}'),
                  ]),
                ),
                const SizedBox(height: 20),
                if (['waiting_payment', 'completed'].contains(p.statusPesanan)) ...[
                  ElevatedButton(
                    onPressed: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => BillDetailPage(orderId: p.idPemesanan, isMitra: false))),
                    child: const Text('Lihat tagihan'),
                  ),
                  const SizedBox(height: 10),
                ],
                if (p.statusPesanan == 'completed' && p.idTeknisi != null) ...[
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReviewPage(
                          orderId: p.idPemesanan,
                          idTeknisi: p.idTeknisi!,
                          namaTeknisi: p.namaTeknisi ?? 'Mitra',
                          namaKategori: p.namaKategori,
                        ),
                      ),
                    ),
                    child: const Text('Beri ulasan'),
                  ),
                  const SizedBox(height: 10),
                ],
                if (canCancel)
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.dangerBg, side: BorderSide.none, minimumSize: const Size(double.infinity, 50)),
                    onPressed: () => OrderRepository().batalkanPesanan(p.idPemesanan),
                    child: const Text('Batalkan pesanan', style: TextStyle(color: AppColors.dangerText, fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _stepper(String current) {
    final steps = [
      ('searching', 'Mencari Teknisi'),
      ('accepted', 'Teknisi Ditemukan'),
      ('on_the_way', 'Teknisi Menuju Lokasi'),
      ('in_progress', 'Sedang Dikerjakan'),
      ('completed', 'Selesai'),
    ];
    int idx = steps.indexWhere((s) => s.$1 == current);
    if (current == 'waiting_payment') idx = 3;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: appCardDecoration(),
      child: Column(
        children: List.generate(steps.length, (i) {
          final passed = i <= idx;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Icon(passed ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: passed ? AppColors.primary : AppColors.textSecondary, size: 20),
              const SizedBox(width: 10),
              Text(steps[i].$2, style: TextStyle(fontWeight: passed ? FontWeight.w600 : FontWeight.normal)),
            ]),
          );
        }),
      ),
    );
  }
}