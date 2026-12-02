import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/image_compressor.dart';

class KycRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Proses 2.2: Simpan foto KTP terkompres (maks. 300 KB) ke koleksi 'berkas'
  Future<String> simpanBerkasKTP({required String uidMitra, required File fotoKtp}) async {
    final base64Ktp = await ImageCompressorHelper.compressToBase64(fotoKtp, maxKB: 300);

    final lama = await _db
        .collection('berkas')
        .where('id_pemilik', isEqualTo: uidMitra)
        .where('jenis', isEqualTo: 'ktp')
        .get();
    for (final doc in lama.docs) {
      await doc.reference.delete();
    }

    final ref = _db.collection('berkas').doc();
    await ref.set({
      'id_berkas': ref.id,
      'id_pemilik': uidMitra,
      'jenis': 'ktp',
      'id_pemesanan': null,
      'data_base64': base64Ktp,
      'tanggal': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// Proses 2.1: Pengajuan ulang KYC
  Future<void> ajukanKYC({
    required String uidMitra,
    required List<String> keahlian,
    required int pengalamanTahun,
    required File fotoKtp,
  }) async {
    if (keahlian.isEmpty) throw Exception('Pilih minimal satu kategori keahlian.');
    final idBerkas = await simpanBerkasKTP(uidMitra: uidMitra, fotoKtp: fotoKtp);
    await _db.collection('mitra_teknisi').doc(uidMitra).update({
      'keahlian': keahlian,
      'pengalaman_tahun': pengalamanTahun,
      'id_berkas_ktp': idBerkas,
      'status_kyc': 'pending',
      'alasan_penolakan': null,
    });
  }

  /// Proses 2.3: Ambil base64 KTP untuk Admin
  Future<String?> ambilFotoKtpBase64(String idBerkasKtp) async {
    final doc = await _db.collection('berkas').doc(idBerkasKtp).get();
    if (!doc.exists) return null;
    return doc.data()?['data_base64'] as String?;
  }

  /// Proses 2.4: Putuskan verifikasi KYC dengan Transaksi Firestore
  Future<void> putuskanKYC({
    required String uidMitra,
    required String uidAdmin,
    required bool setujui,
    String? alasanPenolakan,
  }) async {
    if (!setujui && (alasanPenolakan == null || alasanPenolakan.trim().length < 10)) {
      throw Exception('Alasan penolakan minimal 10 karakter.');
    }
    final mitraRef = _db.collection('mitra_teknisi').doc(uidMitra);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(mitraRef);
      if (!snap.exists) throw Exception('Data mitra tidak ditemukan.');
      if (snap.data()?['status_kyc'] != 'pending') {
        throw Exception('Keputusan sudah ditetapkan admin lain.');
      }
      tx.update(mitraRef, {
        'status_kyc': setujui ? 'verified' : 'rejected',
        'alasan_penolakan': setujui ? null : alasanPenolakan!.trim(),
        'id_admin': uidAdmin,
      });
    });
  }
}