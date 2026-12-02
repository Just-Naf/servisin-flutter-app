import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/servisin_models.dart';
import '../auth/session_controller.dart';
import '../auth/profile_page.dart';
import 'search_technician_page.dart';
import 'order_form_page.dart';
import 'order_list_page.dart';

class HomePelangganPage extends StatefulWidget {
  const HomePelangganPage({super.key});

  @override
  State<HomePelangganPage> createState() => _HomePelangganPageState();
}

class _HomePelangganPageState extends State<HomePelangganPage> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [const _BerandaContent(), const OrderListPage(), const ProfilePage(role: 'pelanggan')];
    return Scaffold(
      body: pages[_navIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary.withOpacity(0.12),
        onDestinationSelected: (idx) => setState(() => _navIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: AppColors.primary), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long, color: AppColors.primary), label: 'Pesanan'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: AppColors.primary), label: 'Profil'),
        ],
      ),
    );
  }
}

class _BerandaContent extends StatelessWidget {
  const _BerandaContent();

  @override
  Widget build(BuildContext context) {
    final namaDepan = (context.watch<SessionController>().pelanggan?.nama ?? 'Pelanggan').split(' ').first;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Halo, $namaDepan', style: Theme.of(context).textTheme.headlineSmall),
            Text('Apa yang perlu diperbaiki hari ini?', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchTechnicianPage())),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: appCardDecoration(),
                child: const Row(children: [
                  Icon(Icons.search, color: AppColors.primary),
                  SizedBox(width: 12),
                  Text('Cari teknisi atau kategori', style: TextStyle(color: AppColors.textSecondary)),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Perbaikan rumah,\nlebih mudah',
                            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        const Text('Temukan teknisi sesuai kebutuhanmu.', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white, foregroundColor: AppColors.primary, minimumSize: const Size(130, 40)),
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchTechnicianPage())),
                          child: const Text('Cari teknisi', style: TextStyle(fontSize: 14)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.handyman_outlined, color: Colors.white, size: 42),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Kategori jasa', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('kategori_jasa').where('aktif', isEqualTo: true).snapshots(),
              builder: (context, snap) {
                final listKat = snap.hasData && snap.data!.docs.isNotEmpty
                    ? snap.data!.docs.map((d) => KategoriJasaModel.fromDoc(d)).toList()
                    : [
                  KategoriJasaModel(idKategori: 'listrik', idAdmin: 'ADM001', namaKategori: 'Listrik', deskripsi: 'Instalasi listrik', estimasiMin: 50000, estimasiMaks: 150000),
                  KategoriJasaModel(idKategori: 'ac', idAdmin: 'ADM001', namaKategori: 'AC', deskripsi: 'Servis AC', estimasiMin: 65000, estimasiMaks: 200000),
                  KategoriJasaModel(idKategori: 'air', idAdmin: 'ADM001', namaKategori: 'Pipa', deskripsi: 'Saluran air', estimasiMin: 50000, estimasiMaks: 175000),
                ];
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: listKat.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10),
                  itemBuilder: (context, i) {
                    final k = listKat[i];
                    return InkWell(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderFormPage(kategoriAwal: k))),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: appCardDecoration(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(_iconKat(k.idKategori), color: AppColors.primary, size: 28),
                            const SizedBox(height: 8),
                            Text(k.namaKategori, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Teknisi tersedia', style: Theme.of(context).textTheme.titleMedium),
                TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchTechnicianPage())),
                  child: const Text('Lihat semua', style: TextStyle(color: AppColors.primary)),
                ),
              ],
            ),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('mitra_teknisi').where('status_kyc', isEqualTo: 'verified').limit(3).snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final list = snap.data!.docs.map((d) => MitraTeknisiModel.fromDoc(d)).toList();
                if (list.isEmpty) return const Text('Belum ada mitra teknisi terverifikasi.');
                return Column(
                  children: list.map((m) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: appCardDecoration(),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.12),
                        child: Text(m.nama[0].toUpperCase(), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ),
                      title: Text(m.nama, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${m.keahlian.join(", ").toUpperCase()} · ★ ${m.ratingRata2.toStringAsFixed(1)}', style: const TextStyle(fontSize: 13)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TechnicianDetailProfilePage(mitra: m))),
                    ),
                  )).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconKat(String id) {
    if (id.contains('listrik')) return Icons.bolt;
    if (id.contains('ac')) return Icons.ac_unit;
    if (id.contains('air') || id.contains('pipa')) return Icons.water_drop_outlined;
    return Icons.build_outlined;
  }
}