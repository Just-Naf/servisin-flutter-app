import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/servisin_models.dart';
import 'location_service.dart';

class MitraStatusController extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final MitraLocationService _locService = MitraLocationService();
  bool isOnline = false;

  /// Proses 3.1 & 3.2: Validasi status KYC verified lalu aktifkan/matikan lokasi berkala
  Future<void> ubahStatusOnline(MitraTeknisiModel mitra, bool aktifkan) async {
    if (aktifkan) {
      if (mitra.statusKyc != 'verified' || !mitra.aktif) {
        throw Exception('Akun Anda belum diverifikasi admin.');
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi diperlukan agar bisa menerima pesanan.');
      }
      await _db.collection('mitra_teknisi').doc(mitra.idTeknisi).update({'status_online': true});
      await _locService.mulaiKirimLokasi(mitra.idTeknisi);
      isOnline = true;
    } else {
      _locService.hentikan();
      await _db.collection('mitra_teknisi').doc(mitra.idTeknisi).update({'status_online': false});
      isOnline = false;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _locService.hentikan();
    super.dispose();
  }
}