import 'package:flutter/material.dart';
import '../../models/servisin_models.dart';
import 'profile_repository.dart';

class SessionController extends ChangeNotifier {
  final ProfileRepository _profileRepo = ProfileRepository();
  String? currentUid;
  String? currentRole;
  PelangganModel? pelanggan;
  MitraTeknisiModel? mitra;

  Future<void> muatSesi(String uid, String role) async {
    currentUid = uid;
    currentRole = role;
    if (role == 'pelanggan') {
      pelanggan = await _profileRepo.ambilProfilPelanggan(uid);
    } else if (role == 'mitra') {
      mitra = await _profileRepo.ambilProfilMitra(uid);
    }
    notifyListeners();
  }

  void bersihkanSesi() {
    currentUid = null;
    currentRole = null;
    pelanggan = null;
    mitra = null;
    notifyListeners();
  }
}