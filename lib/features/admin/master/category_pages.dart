import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme.dart';
import '../../../core/formatters.dart';
import '../../../models/servisin_models.dart';

class AdminCategoryListPage extends StatelessWidget {
  final String adminUid;
  const AdminCategoryListPage({super.key, required this.adminUid});

  void _bukaForm(BuildContext context, {KategoriJasaModel? existing}) {
    final namaCtrl = TextEditingController(text: existing?.namaKategori ?? '');
    final deskCtrl = TextEditingController(text: existing?.deskripsi ?? '');
    final minCtrl = TextEditingController(text: (existing?.estimasiMin ?? 50000).toString());
    final maxCtrl = TextEditingController(text: (existing?.estimasiMaks ?? 150000).toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Tambah kategori' : 'Edit kategori'),
        content: SizedBox(
          width: 420,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama kategori')),
            const SizedBox(height: 12),
            TextField(controller: deskCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Deskripsi')),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Estimasi Min'))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: maxCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Estimasi Maks'))),
            ]),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(140, 44)),
            onPressed: () async {
              final id = existing?.idKategori ?? namaCtrl.text.trim().toLowerCase().replaceAll(' ', '_');
              await FirebaseFirestore.instance.collection('kategori_jasa').doc(id).set({
                'id_kategori': id,
                'id_admin': adminUid,
                'nama_kategori': namaCtrl.text.trim(),
                'deskripsi': deskCtrl.text.trim(),
                'estimasi_min': int.tryParse(minCtrl.text) ?? 50000,
                'estimasi_maks': int.tryParse(maxCtrl.text) ?? 150000,
                'aktif': true,
              });
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Kategori jasa', style: Theme.of(context).textTheme.headlineSmall),
            ElevatedButton(style: ElevatedButton.styleFrom(minimumSize: const Size(160, 46)), onPressed: () => _bukaForm(context), child: const Text('Tambah kategori')),
          ]),
          const SizedBox(height: 18),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('kategori_jasa').snapshots(),
            builder: (_, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final list = snap.data!.docs.map((d) => KategoriJasaModel.fromDoc(d)).toList();
              return Container(
                width: double.infinity,
                decoration: appCardDecoration(),
                child: DataTable(
                  columns: const [DataColumn(label: Text('Kategori')), DataColumn(label: Text('Deskripsi')), DataColumn(label: Text('Estimasi')), DataColumn(label: Text('Aksi'))],
                  rows: list.map((k) => DataRow(cells: [
                    DataCell(Text(k.namaKategori, style: const TextStyle(fontWeight: FontWeight.bold))),
                    DataCell(Text(k.deskripsi)),
                    DataCell(Text('${AppFormatters.formatRupiah(k.estimasiMin)} - ${AppFormatters.formatRupiah(k.estimasiMaks)}')),
                    DataCell(OutlinedButton(onPressed: () => _bukaForm(context, existing: k), child: const Text('Edit'))),
                  ])).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}