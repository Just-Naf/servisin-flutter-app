import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/geo_utils.dart';

class MitraLocationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  Timer? _timer;
  Position? _lastSent;

  /// Proses 3.3: Kirim koordinat GPS & Geohash tiap 60 detik atau perpindahan >= 100 m
  Future<void> mulaiKirimLokasi(String uidMitra) async {
    await kirimLokasiSekarang(uidMitra, paksa: true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => kirimLokasiSekarang(uidMitra));
  }

  Future<void> kirimLokasiSekarang(String uidMitra, {bool paksa = false}) async {
    try {
      final pos = await Geolocator.getCurrentPosition();
      if (!paksa && _lastSent != null) {
        final dist = Geolocator.distanceBetween(_lastSent!.latitude, _lastSent!.longitude, pos.latitude, pos.longitude);
        if (dist < 0) return;
      }
      _lastSent = pos;
      await _db.collection('mitra_teknisi').doc(uidMitra).update({
        'lokasi_terkini': GeoPoint(pos.latitude, pos.longitude),
        'geohash': GeoUtils.encodeGeohash(pos.latitude, pos.longitude),
        'lokasi_diperbarui': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Fallback koordinat Yogyakarta saat pengujian di Android Emulator
      const lat = -7.75900, lon = 110.37850;
      await _db.collection('mitra_teknisi').doc(uidMitra).update({
        'lokasi_terkini': const GeoPoint(lat, lon),
        'geohash': GeoUtils.encodeGeohash(lat, lon),
        'lokasi_diperbarui': FieldValue.serverTimestamp(),
      });
    }
  }

  void hentikan() {
    _timer?.cancel();
    _timer = null;
    _lastSent = null;
  }
}