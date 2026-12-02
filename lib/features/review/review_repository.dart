import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> validasiUlasan({required String idPemesanan, required String uidPelanggan}) async {
    final orderSnap = await _db.collection('pemesanan').doc(idPemesanan).get();
    if (!orderSnap.exists || orderSnap.data()!['id_pelanggan'] != uidPelanggan || orderSnap.data()!['status_pesanan'] != 'completed') {
      throw Exception('Ulasan hanya dapat diberikan untuk pesanan selesai.');
    }
    final existing = await _db.collection('ulasan').doc(idPemesanan).get();
    if (existing.exists) throw Exception('Ulasan untuk pesanan ini sudah ada.');
  }

  /// Proses 8.2 & 8.3: Simpan ulasan & hitung ulang rating rata-rata via Batched Write
  Future<void> simpanUlasan({
    required String idPemesanan,
    required String uidPelanggan,
    required String namaPelanggan,
    required String uidTeknisi,
    required int nilaiRating,
    String komentar = '',
  }) async {
    if (nilaiRating < 1 || nilaiRating > 5) throw Exception('Rating harus 1 sampai 5 bintang.');
    await validasiUlasan(idPemesanan: idPemesanan, uidPelanggan: uidPelanggan);

    final mitraRef = _db.collection('mitra_teknisi').doc(uidTeknisi);
    final mSnap = await mitraRef.get();
    final rataLama = (mSnap.data()?['rating_rata2'] ?? 0.0).toDouble();
    final jumlahLama = (mSnap.data()?['jumlah_ulasan'] ?? 0).toInt();
    final jumlahBaru = jumlahLama + 1;
    final rataBaru = double.parse(((rataLama * jumlahLama + nilaiRating) / jumlahBaru).toStringAsFixed(2));

    final batch = _db.batch();
    batch.set(_db.collection('ulasan').doc(idPemesanan), {
      'id_ulasan': idPemesanan,
      'id_pemesanan': idPemesanan,
      'id_pelanggan': uidPelanggan,
      'id_teknisi': uidTeknisi,
      'nama_pelanggan': namaPelanggan,
      'nilai_rating': nilaiRating,
      'komentar': komentar.trim(),
      'tanggal': FieldValue.serverTimestamp(),
    });
    batch.update(mitraRef, {'rating_rata2': rataBaru, 'jumlah_ulasan': jumlahBaru});
    await batch.commit();
  }
}