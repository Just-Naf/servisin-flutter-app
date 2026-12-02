import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme.dart';
import '../../../models/servisin_models.dart';
import '../../auth/auth_repository.dart';
import '../admin_login_page.dart';

class AdminProfileAndSettingsPage extends StatefulWidget {
  final String adminUid;
  final JsonMap adminData;
  const AdminProfileAndSettingsPage({super.key, required this.adminUid, required this.adminData});

  @override
  State<AdminProfileAndSettingsPage> createState() => _AdminProfileAndSettingsPageState();
}

class _AdminProfileAndSettingsPageState extends State<AdminProfileAndSettingsPage> {
  final _komisiCtrl = TextEditingController(text: '10');
  final _radiusCtrl = TextEditingController(text: '10');
  final _timeoutCtrl = TextEditingController(text: '30');

  @override
  void initState() {
    super.initState();
    FirebaseFirestore.instance.collection('pengaturan').doc('sistem').get().then((doc) {
      if (doc.exists && mounted) {
        setState(() {
          _komisiCtrl.text = (doc.data()?['komisi_persen'] ?? 10).toString();
          _radiusCtrl.text = (doc.data()?['radius_km'] ?? 10).toString();
          _timeoutCtrl.text = (doc.data()?['timeout_tawaran_detik'] ?? 30).toString();
        });
      }
    });
  }

  Future<void> _simpan() async {
    final radius = int.tryParse(_radiusCtrl.text) ?? 10;
    if (radius < 1 || radius > 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Radius pencarian wajib antara 1–10 km.')));
      return;
    }
    await FirebaseFirestore.instance.collection('pengaturan').doc('sistem').set({
      'id_pengaturan': 'sistem',
      'komisi_persen': double.tryParse(_komisiCtrl.text) ?? 10.0,
      'radius_km': radius,
      'timeout_tawaran_detik': int.tryParse(_timeoutCtrl.text) ?? 30,
      'batas_pencarian_detik': 180,
      'lokasi_kedaluwarsa_menit': 3,
      'maks_pesanan_aktif': 1,
    }, SetOptions(merge: true));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengaturan sistem tersimpan.')));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profil admin & pengaturan sistem', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: appCardDecoration(),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Informasi akun', style: Theme.of(context).textTheme.titleMedium),
                    const Divider(height: 22),
                    Text('Nama: ${widget.adminData['nama'] ?? '-'}'),
                    Text('Email: ${widget.adminData['email'] ?? '-'}'),
                    Text('Level akses: ${widget.adminData['level_akses'] ?? 'super_admin'}'),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(backgroundColor: AppColors.dangerBg, side: BorderSide.none, minimumSize: const Size(double.infinity, 48)),
                      icon: const Icon(Icons.logout, color: AppColors.dangerText),
                      label: const Text('Keluar dari akun', style: TextStyle(color: AppColors.dangerText, fontWeight: FontWeight.bold)),
                      onPressed: () async {
                        await AuthRepository().keluar();
                        if (!context.mounted) return;
                        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AdminLoginPage()), (_) => false);
                      },
                    ),
                  ]),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: appCardDecoration(),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Parameter operasional (pengaturan/sistem)', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 14),
                    TextField(controller: _komisiCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Komisi Platform (%)')),
                    const SizedBox(height: 12),
                    TextField(controller: _radiusCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Radius Pencarian (1–10 km)')),
                    const SizedBox(height: 12),
                    TextField(controller: _timeoutCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Batas Waktu Tawaran (detik)')),
                    const SizedBox(height: 18),
                    ElevatedButton(onPressed: _simpan, child: const Text('Simpan pengaturan')),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}