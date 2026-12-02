import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme.dart';
import '../../models/servisin_models.dart';
import 'order_form_page.dart';

class SearchTechnicianPage extends StatefulWidget {
  const SearchTechnicianPage({super.key});

  @override
  State<SearchTechnicianPage> createState() => _SearchTechnicianPageState();
}

class _SearchTechnicianPageState extends State<SearchTechnicianPage> {
  String _query = '';
  bool _onlyOnline = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cari teknisi')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
              decoration: const InputDecoration(hintText: 'Cari nama atau keahlian', prefixIcon: Icon(Icons.search)),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: FilterChip(label: const Text('Online saja'), selected: _onlyOnline, onSelected: (v) => setState(() => _onlyOnline = v)),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('mitra_teknisi').where('status_kyc', isEqualTo: 'verified').snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final filtered = snap.data!.docs.map((d) => MitraTeknisiModel.fromDoc(d)).where((m) {
                    if (_onlyOnline && !m.statusOnline) return false;
                    if (_query.isNotEmpty) {
                      return m.nama.toLowerCase().contains(_query) || m.keahlian.join(' ').toLowerCase().contains(_query);
                    }
                    return true;
                  }).toList();

                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final m = filtered[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: appCardDecoration(),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primary.withOpacity(0.12),
                            child: Text(m.nama[0].toUpperCase(), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                          ),
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(m.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                              statusPill(
                                m.statusOnline ? 'Online' : 'Offline',
                                bg: m.statusOnline ? AppColors.successBg : AppColors.background,
                                fg: m.statusOnline ? AppColors.successText : AppColors.textSecondary,
                              ),
                            ],
                          ),
                          subtitle: Text('${m.keahlian.join(", ").toUpperCase()} · ★ ${m.ratingRata2.toStringAsFixed(1)} (${m.jumlahUlasan} ulasan)',
                              style: const TextStyle(fontSize: 13)),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TechnicianDetailProfilePage(mitra: m))),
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
    );
  }
}

class TechnicianDetailProfilePage extends StatelessWidget {
  final MitraTeknisiModel mitra;
  const TechnicianDetailProfilePage({super.key, required this.mitra});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil teknisi')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: Text(mitra.nama[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 10),
                  Text(mitra.nama, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(mitra.keahlian.join(' & ').toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      Text(' ${mitra.ratingRata2.toStringAsFixed(1)}  ', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      statusPill('Terverifikasi', bg: AppColors.successBg, fg: AppColors.successText),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text('Ulasan pelanggan', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('ulasan').where('id_teknisi', isEqualTo: mitra.idTeknisi).snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData || snap.data!.docs.isEmpty) return const Text('Belum ada ulasan.');
                  return ListView.builder(
                    itemCount: snap.data!.docs.length,
                    itemBuilder: (context, i) {
                      final u = snap.data!.docs[i].data() as Map<String, dynamic>;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: appCardDecoration(),
                        child: ListTile(
                          title: Text('★ ${u['nilai_rating']}.0', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(u['komentar'] ?? ''),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderFormPage(preferredMitra: mitra))),
              child: const Text('Buat pesanan'),
            ),
          ],
        ),
      ),
    );
  }
}