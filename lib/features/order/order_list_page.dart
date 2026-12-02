import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/formatters.dart';
import '../../models/servisin_models.dart';
import '../auth/session_controller.dart';
import 'order_tracking_page.dart';

class OrderListPage extends StatelessWidget {
  const OrderListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<SessionController>().currentUid ?? '';
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text('Pesanan saya', style: Theme.of(context).textTheme.headlineSmall),
              ),
              const TabBar(
                labelColor: AppColors.primary,
                indicatorColor: AppColors.primary,
                tabs: [Tab(text: 'Berlangsung'), Tab(text: 'Riwayat'), Tab(text: 'Dibatalkan')],
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('pemesanan').where('id_pelanggan', isEqualTo: uid).snapshots(),
                  builder: (context, snap) {
                    if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                    final all = snap.data!.docs.map((d) => PemesananModel.fromDoc(d)).toList();
                    return TabBarView(
                      children: [
                        _list(context, all.where((p) => ['searching', 'accepted', 'on_the_way', 'in_progress', 'waiting_payment'].contains(p.statusPesanan)).toList()),
                        _list(context, all.where((p) => p.statusPesanan == 'completed').toList()),
                        _list(context, all.where((p) => ['cancelled', 'unmatched'].contains(p.statusPesanan)).toList()),
                      ],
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

  Widget _list(BuildContext context, List<PemesananModel> items) {
    if (items.isEmpty) return const Center(child: Text('Belum ada pesanan pada tab ini.'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final p = items[i];
        final isDone = p.statusPesanan == 'completed';
        final isCancel = p.statusPesanan == 'cancelled' || p.statusPesanan == 'unmatched';
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: appCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  statusPill(
                    AppFormatters.labelStatusPesanan(p.statusPesanan),
                    bg: isDone ? AppColors.successBg : (isCancel ? AppColors.dangerBg : AppColors.warningBg),
                    fg: isDone ? AppColors.successText : (isCancel ? AppColors.dangerText : AppColors.warningText),
                  ),
                  Text('#${p.idPemesanan.substring(0, 6).toUpperCase()}', style: const TextStyle(fontSize: 13)),
                ],
              ),
              const SizedBox(height: 8),
              Text(p.namaKategori, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(p.namaTeknisi ?? 'Mencari teknisi...', style: const TextStyle(fontSize: 14)),
              const SizedBox(height: 4),
              Text(AppFormatters.formatTanggalWIB(p.tanggal), style: const TextStyle(fontSize: 13)),
              const Divider(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderTrackingPage(orderId: p.idPemesanan))),
                  child: const Text('Detail'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}