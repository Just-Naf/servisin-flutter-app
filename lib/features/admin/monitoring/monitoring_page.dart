import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme.dart';
import '../../../core/formatters.dart';
import '../../../models/servisin_models.dart';

class AdminMonitoringDashboardPage extends StatelessWidget {
  final Map<String, dynamic> adminData;
  final ValueChanged<int> onNavigateMenu;
  const AdminMonitoringDashboardPage({super.key, required this.adminData, required this.onNavigateMenu});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dasbor admin', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('kategori_jasa').snapshots(),
                builder: (_, s) => _stat('${s.data?.docs.length ?? 0}', 'Kategori jasa', AppColors.primary),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('mitra_teknisi').where('status_kyc', isEqualTo: 'pending').snapshots(),
                builder: (_, s) => _stat('${s.data?.docs.length ?? 0}', 'Menunggu verifikasi', AppColors.warningText),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('tagihan').where('status_pembayaran', isEqualTo: 'Lunas').snapshots(),
                builder: (_, s) {
                  num komisi = 0;
                  for (final d in s.data?.docs ?? []) {
                    komisi += (d.data() as Map<String, dynamic>)['komisi_platform'] ?? 0;
                  }
                  return _stat(AppFormatters.formatRupiah(komisi), 'Total komisi platform', AppColors.successText);
                },
              ),
            ),
          ]),
          const SizedBox(height: 24),
          Text('Monitoring transaksi terkini', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('pemesanan').limit(20).snapshots(),
            builder: (_, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final list = snap.data!.docs.map((d) => PemesananModel.fromDoc(d)).toList();
              return Container(
                width: double.infinity,
                decoration: appCardDecoration(),
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('ID')),
                    DataColumn(label: Text('Kategori')),
                    DataColumn(label: Text('Pelanggan')),
                    DataColumn(label: Text('Teknisi')),
                    DataColumn(label: Text('Status')),
                  ],
                  rows: list.map((p) => DataRow(cells: [
                    DataCell(Text('#${p.idPemesanan.substring(0, 6).toUpperCase()}')),
                    DataCell(Text(p.namaKategori)),
                    DataCell(Text(p.namaPelanggan)),
                    DataCell(Text(p.namaTeknisi ?? '-')),
                    DataCell(Text(AppFormatters.labelStatusPesanan(p.statusPesanan))),
                  ])).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _stat(String val, String label, Color color) => Container(
    padding: const EdgeInsets.all(20),
    decoration: appCardDecoration(),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(val, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(fontSize: 14)),
    ]),
  );
}