import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme.dart';
import '../../../models/servisin_models.dart';
import '../../kyc/kyc_repository.dart';

class AdminKycListPage extends StatefulWidget {
  final String adminUid;
  const AdminKycListPage({super.key, required this.adminUid});

  @override
  State<AdminKycListPage> createState() => _AdminKycListPageState();
}

class _AdminKycListPageState extends State<AdminKycListPage> {
  final _kycRepo = KycRepository();
  String _tab = 'pending';
  MitraTeknisiModel? _selected;

  Future<void> _putuskan(MitraTeknisiModel m, {required bool setuju}) async {
    String? alasan;
    if (!setuju) {
      final ctrl = TextEditingController();
      alasan = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Alasan penolakan KYC'),
          content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'Minimal 10 karakter')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerText, minimumSize: const Size(110, 42)),
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: const Text('Tolak KYC'),
            ),
          ],
        ),
      );
      if (alasan == null) return;
    }

    try {
      await _kycRepo.putuskanKYC(uidMitra: m.idTeknisi, uidAdmin: widget.adminUid, setujui: setuju, alasanPenolakan: alasan);
      setState(() => _selected = null);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_selected != null) {
      final m = _selected!;
      return SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(icon: const Icon(Icons.arrow_back), label: const Text('Kembali'), onPressed: () => setState(() => _selected = null)),
            Text('Detail verifikasi: ${m.nama}', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: appCardDecoration(),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Email: ${m.email}'),
                      Text('No HP: ${m.noHp}'),
                      Text('Keahlian: ${m.keahlian.join(", ").toUpperCase()}'),
                      const SizedBox(height: 14),
                      const Text('Foto KTP:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      if (m.idBerkasKtp != null)
                        FutureBuilder<String?>(
                          future: _kycRepo.ambilFotoKtpBase64(m.idBerkasKtp!),
                          builder: (_, s) {
                            if (!s.hasData) return const Text('Memuat foto KTP...');
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(base64Decode(s.data!), height: 220, fit: BoxFit.contain),
                            );
                          },
                        )
                      else
                        const Text('Belum ada foto KTP.'),
                    ]),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: appCardDecoration(),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text('Keputusan verifikasi', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 16),
                      Row(children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(backgroundColor: AppColors.dangerBg, side: BorderSide.none, minimumSize: const Size(0, 48)),
                            onPressed: () => _putuskan(m, setuju: false),
                            child: const Text('Tolak', style: TextStyle(color: AppColors.dangerText, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(onPressed: () => _putuskan(m, setuju: true), child: const Text('Setujui verifikasi')),
                        ),
                      ]),
                    ]),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Verifikasi teknisi', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 14),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('Menunggu'), selected: _tab == 'pending', onSelected: (_) => setState(() => _tab = 'pending')),
            ChoiceChip(label: const Text('Terverifikasi'), selected: _tab == 'verified', onSelected: (_) => setState(() => _tab = 'verified')),
            ChoiceChip(label: const Text('Ditolak'), selected: _tab == 'rejected', onSelected: (_) => setState(() => _tab = 'rejected')),
          ]),
          const SizedBox(height: 16),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('mitra_teknisi').where('status_kyc', isEqualTo: _tab).snapshots(),
            builder: (_, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final list = snap.data!.docs.map((d) => MitraTeknisiModel.fromDoc(d)).toList();
              return Container(
                width: double.infinity,
                decoration: appCardDecoration(),
                child: DataTable(
                  columns: const [DataColumn(label: Text('Mitra')), DataColumn(label: Text('Keahlian')), DataColumn(label: Text('Status')), DataColumn(label: Text('Aksi'))],
                  rows: list.map((m) => DataRow(cells: [
                    DataCell(Text(m.nama, style: const TextStyle(fontWeight: FontWeight.bold))),
                    DataCell(Text(m.keahlian.join(', ').toUpperCase())),
                    DataCell(Text(m.statusKyc.toUpperCase())),
                    DataCell(OutlinedButton(onPressed: () => setState(() => _selected = m), child: const Text('Tinjau'))),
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