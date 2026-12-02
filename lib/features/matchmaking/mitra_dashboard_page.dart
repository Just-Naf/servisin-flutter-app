import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/servisin_models.dart';
import '../auth/session_controller.dart';
import '../auth/profile_page.dart';
import '../mitra_status/status_controller.dart';
import 'incoming_orders_page.dart';

class MitraDashboardPage extends StatefulWidget {
  const MitraDashboardPage({super.key});

  @override
  State<MitraDashboardPage> createState() => _MitraDashboardPageState();
}

class _MitraDashboardPageState extends State<MitraDashboardPage> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [const _MitraBerandaContent(), const MitraOrderListPage(), const ProfilePage(role: 'mitra')];
    return Scaffold(
      body: pages[_navIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary.withOpacity(0.12),
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: AppColors.primary), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment, color: AppColors.primary), label: 'Pesanan'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: AppColors.primary), label: 'Profil'),
        ],
      ),
    );
  }
}

class _MitraBerandaContent extends StatelessWidget {
  const _MitraBerandaContent();

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<SessionController>().currentUid ?? '';
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('mitra_teknisi').doc(uid).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final mitra = MitraTeknisiModel.fromDoc(snap.data!);
        final isVerified = mitra.statusKyc == 'verified';

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Halo, ${mitra.nama.split(" ").first}', style: Theme.of(context).textTheme.headlineSmall),
                Text('Dasbor mitra teknisi', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ketersediaan', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(mitra.statusOnline ? 'Siap menerima pesanan' : 'Sedang Offline',
                                style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                          ),
                          Switch(
                            value: mitra.statusOnline,
                            activeColor: AppColors.primary,
                            activeTrackColor: Colors.white,
                            onChanged: !isVerified
                                ? null
                                : (val) async {
                              try {
                                await context.read<MitraStatusController>().ubahStatusOnline(mitra, val);
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
                                }
                              }
                            },
                          ),
                        ],
                      ),
                      Text(
                        isVerified
                            ? 'Akun terverifikasi'
                            : (mitra.statusKyc == 'rejected'
                            ? 'KYC Ditolak: ${mitra.alasanPenolakan ?? "-"}'
                            : 'Menunggu verifikasi admin (sakelar dikunci)'),
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('pemesanan')
                      .where('id_teknisi_ditawari', isEqualTo: uid)
                      .where('status_pesanan', isEqualTo: 'searching')
                      .snapshots(),
                  builder: (context, offerSnap) {
                    final offers = offerSnap.hasData
                        ? offerSnap.data!.docs.map((d) => PemesananModel.fromDoc(d)).toList()
                        : <PemesananModel>[];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(child: _box('${offers.length}', 'Pesanan masuk')),
                          const SizedBox(width: 12),
                          Expanded(child: _box('★ ${mitra.ratingRata2.toStringAsFixed(1)}', 'Rating rata-rata')),
                        ]),
                        const SizedBox(height: 20),
                        Text('Pesanan masuk', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        if (offers.isEmpty)
                          const Text('Belum ada tawaran pesanan masuk.')
                        else
                          ...offers.map((o) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: appCardDecoration(),
                            child: ListTile(
                              title: Text(o.namaKategori, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(o.namaPelanggan),
                              trailing: ElevatedButton(
                                style: ElevatedButton.styleFrom(minimumSize: const Size(110, 40)),
                                onPressed: () => Navigator.push(context,
                                    MaterialPageRoute(builder: (_) => MitraOrderDetailAndStatusPage(orderId: o.idPemesanan))),
                                child: const Text('Tinjau', style: TextStyle(fontSize: 14)),
                              ),
                            ),
                          )),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _box(String val, String label) => Container(
    padding: const EdgeInsets.all(16),
    decoration: appCardDecoration(),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(val, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary)),
      Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
    ]),
  );
}