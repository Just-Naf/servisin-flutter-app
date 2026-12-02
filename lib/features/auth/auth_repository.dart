import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../kyc/kyc_repository.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final KycRepository _kycRepo = KycRepository();

  Future<void> daftarPelanggan({
    required String nama,
    required String email,
    required String noHp,
    required String alamat,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    final uid = cred.user!.uid;
    await _db.collection('pelanggan').doc(uid).set({
      'id_pelanggan': uid,
      'nama': nama.trim(),
      'email': email.trim(),
      'no_hp': noHp.trim(),
      'alamat': alamat.trim(),
      'tanggal_daftar': FieldValue.serverTimestamp(),
    });
  }

  Future<void> daftarMitra({
    required String nama,
    required String email,
    required String noHp,
    required List<String> keahlian,
    required int pengalamanTahun,
    required File fotoKtp,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    final uid = cred.user!.uid;
    final idBerkasKtp = await _kycRepo.simpanBerkasKTP(uidMitra: uid, fotoKtp: fotoKtp);

    await _db.collection('mitra_teknisi').doc(uid).set({
      'id_teknisi': uid,
      'id_admin': null,
      'nama': nama.trim(),
      'email': email.trim(),
      'no_hp': noHp.trim(),
      'keahlian': keahlian,
      'pengalaman_tahun': pengalamanTahun,
      'id_berkas_ktp': idBerkasKtp,
      'status_kyc': 'pending',
      'alasan_penolakan': null,
      'aktif': true,
      'status_online': false,
      'sedang_bertugas': false,
      'lokasi_terkini': null,
      'geohash': null,
      'lokasi_diperbarui': null,
      'rating_rata2': 0.0,
      'jumlah_ulasan': 0,
      'tanggal_daftar': FieldValue.serverTimestamp(),
    });
  }

  Future<String> loginDenganPeran({
    required String email,
    required String password,
    required String role,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    final uid = cred.user!.uid;
    final col = role == 'pelanggan' ? 'pelanggan' : (role == 'mitra' ? 'mitra_teknisi' : 'admin');
    final doc = await _db.collection(col).doc(uid).get();

    if (!doc.exists) {
      await _auth.signOut();
      throw Exception('Akun tidak terdaftar sebagai pengguna pada peran ini.');
    }
    if (role == 'mitra' && doc.data()!['aktif'] == false) {
      await _auth.signOut();
      throw Exception('Akun mitra Anda sedang dinonaktifkan oleh admin.');
    }
    return uid;
  }

  Future<void> keluar() => _auth.signOut();
}