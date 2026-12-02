import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/servisin_models.dart';
import '../matchmaking/candidate_finder.dart';

class OrderRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Proses 4.1 & 4.4: Simpan foto kerusakan base64 & buat pesanan berstatus searching
  Future<String> buatPesananBaru({
    required String idPelanggan,
    required String namaPelanggan,
    required KategoriJasaModel kategori,
    required String deskripsiKerusakan,
    required GeoPoint lokasiGps,
    required String alamatLengkap,
    String? fotoBase64,
    String? preferredTeknisiId,
  }) async {
    final orderRef = _db.collection('pemesanan').doc();
    final daftarFoto = <String>[];

    if (fotoBase64 != null && fotoBase64.isNotEmpty) {
      final berkasRef = _db.collection('berkas').doc();
      await berkasRef.set({
        'id_berkas': berkasRef.id,
        'id_pemilik': idPelanggan,
        'jenis': 'kerusakan',
        'id_pemesanan': orderRef.id,
        'data_base64': fotoBase64,
        'tanggal': FieldValue.serverTimestamp(),
      });
      daftarFoto.add(berkasRef.id);
    }

    await orderRef.set({
      'id_pemesanan': orderRef.id,
      'id_pelanggan': idPelanggan,
      'nama_pelanggan': namaPelanggan,
      'id_teknisi': null,
      'nama_teknisi': null,
      'id_kategori': kategori.idKategori,
      'nama_kategori': kategori.namaKategori,
      'deskripsi_kerusakan': deskripsiKerusakan.trim(),
      'foto': daftarFoto,
      'lokasi_gps': lokasiGps,
      'alamat_lengkap': alamatLengkap.trim(),
      'status_pesanan': 'searching',
      'estimasi_min': kategori.estimasiMin,
      'estimasi_maks': kategori.estimasiMaks,
      'id_teknisi_ditawari': null,
      'tawaran_kedaluwarsa': null,
      'daftar_ditolak': <String>[],
      'alasan_batal': null,
      'tanggal': FieldValue.serverTimestamp(),
    });

    await CandidateFinder().tawarkanKeKandidatBerikutnya(
      orderId: orderRef.id,
      preferredTeknisiId: preferredTeknisiId,
    );
    return orderRef.id;
  }

  /// Proses 6.3: Batalkan pesanan sebelum status in_progress memakai Transaksi
  Future<void> batalkanPesanan(String orderId, {String alasan = 'Dibatalkan oleh pelanggan'}) async {
    final orderRef = _db.collection('pemesanan').doc(orderId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(orderRef);
      if (!snap.exists) throw Exception('Pesanan tidak ditemukan.');
      final status = snap.data()!['status_pesanan'];
      if (!['searching', 'unmatched', 'accepted', 'on_the_way'].contains(status)) {
        throw Exception('Pekerjaan sudah dimulai dan tidak dapat dibatalkan.');
      }
      final idTeknisi = snap.data()!['id_teknisi'];
      tx.update(orderRef, {'status_pesanan': 'cancelled', 'alasan_batal': alasan});
      if (idTeknisi != null && idTeknisi.toString().isNotEmpty) {
        tx.update(_db.collection('mitra_teknisi').doc(idTeknisi), {'sedang_bertugas': false});
      }
    });
  }
}