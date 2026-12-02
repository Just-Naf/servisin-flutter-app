import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/servisin_models.dart';

class BillingRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> simpanTagihan({
    required String idPemesanan,
    required String uidTeknisi,
    required String rincianJasa,
    required int biayaJasa,
    required List<JsonMap> rincianSparepart,
  }) async {
    final totalPart = rincianSparepart.fold<int>(
      0,
          (acc, i) => acc + ((i['jumlah'] ?? 1) as int) * ((i['harga_satuan'] ?? 0) as int),
    );
    final totalBiaya = biayaJasa + totalPart;
    if (totalBiaya <= 0) throw Exception('Total biaya harus lebih dari nol.');

    final cfg = await _db.collection('pengaturan').doc('sistem').get();
    final komisiPersen = (cfg.data()?['komisi_persen'] ?? 10).toDouble();
    final komisiRp = (totalBiaya * komisiPersen / 100).round();

    final orderRef = _db.collection('pemesanan').doc(idPemesanan);
    final billRef = _db.collection('tagihan').doc(idPemesanan);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(orderRef);
      if (!snap.exists ||
          snap.data()!['status_pesanan'] != 'in_progress' ||
          snap.data()!['id_teknisi'] != uidTeknisi) {
        throw Exception('Tagihan hanya dapat dibuat saat pesanan sedang dikerjakan.');
      }
      tx.set(billRef, {
        'id_tagihan': billRef.id,
        'id_pemesanan': idPemesanan,
        'rincian_jasa': rincianJasa.trim(),
        'biaya_jasa': biayaJasa,
        'rincian_sparepart': rincianSparepart,
        'total_biaya': totalBiaya,
        'persentase_komisi': komisiPersen,
        'komisi_platform': komisiRp,
        'status_pembayaran': 'Belum Lunas',
        'metode_pembayaran': 'Tunai',
        'dibayar_pelanggan': false,
        'tanggal_terbit': FieldValue.serverTimestamp(),
      });
      tx.update(orderRef, {'status_pesanan': 'waiting_payment'});
    });
  }

  Future<void> tandaiDibayar(String idPemesanan) async {
    await _db.collection('tagihan').doc(idPemesanan).update({
      'dibayar_pelanggan': true,
      'waktu_dibayar_pelanggan': FieldValue.serverTimestamp(),
    });
  }

  Future<void> tandaiLunas({required String idPemesanan, required String uidTeknisi}) async {
    final orderRef = _db.collection('pemesanan').doc(idPemesanan);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(orderRef);
      if (!snap.exists || snap.data()!['status_pesanan'] != 'waiting_payment') {
        throw Exception('Pesanan tidak dalam status menunggu pembayaran.');
      }
      tx.update(_db.collection('tagihan').doc(idPemesanan), {
        'status_pembayaran': 'Lunas',
        'waktu_lunas': FieldValue.serverTimestamp(),
      });
      tx.update(orderRef, {
        'status_pesanan': 'completed',
        'waktu_selesai': FieldValue.serverTimestamp(),
      });
      tx.update(_db.collection('mitra_teknisi').doc(uidTeknisi), {
        'sedang_bertugas': false,
      });
    });
  }
}