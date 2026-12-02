import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/servisin_models.dart';

class ProfileRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<PelangganModel?> ambilProfilPelanggan(String uid) async {
    final doc = await _db.collection('pelanggan').doc(uid).get();
    return doc.exists ? PelangganModel.fromDoc(doc) : null;
  }

  Future<MitraTeknisiModel?> ambilProfilMitra(String uid) async {
    final doc = await _db.collection('mitra_teknisi').doc(uid).get();
    return doc.exists ? MitraTeknisiModel.fromDoc(doc) : null;
  }

  Future<JsonMap?> ambilProfilAdmin(String uid) async {
    final doc = await _db.collection('admin').doc(uid).get();
    return doc.exists ? doc.data() : null;
  }

  Future<void> simpanProfilPelanggan({
    required String uid,
    required String nama,
    required String noHp,
    required String alamat,
  }) async {
    if (nama.trim().length < 2) throw Exception('Nama lengkap minimal 2 karakter.');
    if (noHp.trim().length < 10) throw Exception('Nomor HP tidak valid.');
    await _db.collection('pelanggan').doc(uid).update({
      'nama': nama.trim(),
      'no_hp': noHp.trim(),
      'alamat': alamat.trim(),
    });
  }

  Future<void> simpanProfilMitra({
    required String uid,
    required String nama,
    required String noHp,
  }) async {
    if (nama.trim().length < 2) throw Exception('Nama lengkap minimal 2 karakter.');
    if (noHp.trim().length < 10) throw Exception('Nomor HP tidak valid.');
    await _db.collection('mitra_teknisi').doc(uid).update({
      'nama': nama.trim(),
      'no_hp': noHp.trim(),
    });
  }
}