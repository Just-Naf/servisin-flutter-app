import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/formatters.dart';
import '../auth/session_controller.dart';

class MitraReviewsPage extends StatelessWidget {
  const MitraReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SessionController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Ulasan pelanggan')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    const Icon(Icons.star, color: Colors.amber, size: 28),
                    const SizedBox(width: 8),
                    Text((s.mitra?.ratingRata2 ?? 0.0).toStringAsFixed(1),
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  ]),
                  const Text('dari 5 bintang', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text('Ulasan terbaru', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('ulasan').where('id_teknisi', isEqualTo: s.currentUid ?? '').snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  if (snap.data!.docs.isEmpty) return const Center(child: Text('Belum ada ulasan.'));
                  return ListView.builder(
                    itemCount: snap.data!.docs.length,
                    itemBuilder: (context, i) {
                      final u = snap.data!.docs[i].data() as Map<String, dynamic>;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: appCardDecoration(),
                        child: ListTile(
                          title: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Text('★ ${u['nilai_rating']}.0', style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(AppFormatters.formatTanggalWIB(u['tanggal']), style: const TextStyle(fontSize: 12)),
                          ]),
                          subtitle: Text(u['komentar'] ?? ''),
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