import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/geo_utils.dart';
import '../../models/servisin_models.dart';

class CandidateFinder {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Proses 5.1 & 5.2: Cari teknisi online & verified radius <= 10 km, urut jarak Haversine
  Future<void> tawarkanKeKandidatBerikutnya({
    required String orderId,
    String? preferredTeknisiId,
  }) async {
    final orderDoc = await _db.collection('pemesanan').doc(orderId).get();
    if (!orderDoc.exists) return;
    final order = PemesananModel.fromDoc(orderDoc);
    if (order.statusPesanan != 'searching') return;

    final configDoc = await _db.collection('pengaturan').doc('sistem').get();
    final int radiusKm = (configDoc.data()?['radius_km'] ?? 10).toInt();
    final int timeoutDetik = (configDoc.data()?['timeout_tawaran_detik'] ?? 30).toInt();

    final mitraSnap = await _db
        .collection('mitra_teknisi')
        .where('status_online', isEqualTo: true)
        .where('status_kyc', isEqualTo: 'verified')
        .where('sedang_bertugas', isEqualTo: false)
        .get();

    final kandidatValid = <MapEntry<MitraTeknisiModel, double>>[];
    for (final doc in mitraSnap.docs) {
      final m = MitraTeknisiModel.fromDoc(doc);
      final cocokKeahlian = m.keahlian.any(
            (k) => order.idKategori.contains(k) || k.contains(order.idKategori),
      );
      if (order.daftarDitolak.contains(m.idTeknisi) || !cocokKeahlian) continue;
      final jarak = m.lokasiTerkini == null
          ? 0.0
          : GeoUtils.hitungJarakKm(
              order.lokasiGps.latitude,
              order.lokasiGps.longitude,
              m.lokasiTerkini!.latitude,
              m.lokasiTerkini!.longitude,
            );
      if (jarak <= radiusKm) kandidatValid.add(MapEntry(m, jarak));
    }

    kandidatValid.sort((a, b) {
      if (preferredTeknisiId != null) {
        if (a.key.idTeknisi == preferredTeknisiId) return -1;
        if (b.key.idTeknisi == preferredTeknisiId) return 1;
      }
      final cmp = a.value.compareTo(b.value);
      return cmp != 0 ? cmp : b.key.ratingRata2.compareTo(a.key.ratingRata2);
    });

    if (kandidatValid.isEmpty) {
      await _db.collection('pemesanan').doc(orderId).update({
        'status_pesanan': 'unmatched',
        'id_teknisi_ditawari': null,
      });
      return;
    }

    await _db.collection('pemesanan').doc(orderId).update({
      'id_teknisi_ditawari': kandidatValid.first.key.idTeknisi,
      'tawaran_kedaluwarsa': Timestamp.fromDate(DateTime.now().add(Duration(seconds: timeoutDetik))),
    });
  }
}