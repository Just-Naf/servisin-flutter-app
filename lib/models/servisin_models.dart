import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

typedef JsonMap = Map<String, dynamic>;
class KategoriJasaModel {
  final String idKategori, idAdmin, namaKategori, deskripsi;
  final int estimasiMin, estimasiMaks;
  final bool aktif;

  KategoriJasaModel({
    required this.idKategori,
    required this.idAdmin,
    required this.namaKategori,
    required this.deskripsi,
    required this.estimasiMin,
    required this.estimasiMaks,
    this.aktif = true,
  });

  factory KategoriJasaModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return KategoriJasaModel(
      idKategori: doc.id,
      idAdmin: d['id_admin'] ?? 'ADM001',
      namaKategori: d['nama_kategori'] ?? '',
      deskripsi: d['deskripsi'] ?? '',
      estimasiMin: (d['estimasi_min'] ?? 50000).toInt(),
      estimasiMaks: (d['estimasi_maks'] ?? 150000).toInt(),
      aktif: d['aktif'] ?? true,
    );
  }
}

class PelangganModel {
  final String idPelanggan, nama, email, noHp, alamat;

  PelangganModel({
    required this.idPelanggan,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.alamat,
  });

  factory PelangganModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return PelangganModel(
      idPelanggan: doc.id,
      nama: d['nama'] ?? '',
      email: d['email'] ?? '',
      noHp: d['no_hp'] ?? '',
      alamat: d['alamat'] ?? '',
    );
  }
}

class MitraTeknisiModel {
  final String idTeknisi, nama, email, noHp, statusKyc;
  final List<String> keahlian;
  final int pengalamanTahun, jumlahUlasan;
  final String? idBerkasKtp, alasanPenolakan;
  final bool aktif, statusOnline, sedangBertugas;
  final GeoPoint? lokasiTerkini;
  final Timestamp? lokasiDiperbarui;
  final double ratingRata2;

  MitraTeknisiModel({
    required this.idTeknisi,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.keahlian,
    this.pengalamanTahun = 0,
    this.idBerkasKtp,
    this.statusKyc = 'pending',
    this.alasanPenolakan,
    this.aktif = true,
    this.statusOnline = false,
    this.sedangBertugas = false,
    this.lokasiTerkini,
    this.lokasiDiperbarui,
    this.ratingRata2 = 0.0,
    this.jumlahUlasan = 0,
  });

  factory MitraTeknisiModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final rawK = d['keahlian'];
    final listK = rawK is List
        ? rawK.map((e) => e.toString()).toList()
        : (rawK is String && rawK.isNotEmpty ? [rawK] : <String>[]);
    return MitraTeknisiModel(
      idTeknisi: doc.id,
      nama: d['nama'] ?? '',
      email: d['email'] ?? '',
      noHp: d['no_hp'] ?? '',
      keahlian: listK,
      pengalamanTahun: (d['pengalaman_tahun'] ?? 0).toInt(),
      idBerkasKtp: d['id_berkas_ktp'],
      statusKyc: d['status_kyc'] ?? 'pending',
      alasanPenolakan: d['alasan_penolakan'],
      aktif: d['aktif'] ?? true,
      statusOnline: d['status_online'] ?? false,
      sedangBertugas: d['sedang_bertugas'] ?? false,
      lokasiTerkini: d['lokasi_terkini'] is GeoPoint ? d['lokasi_terkini'] : null,
      lokasiDiperbarui: d['lokasi_diperbarui'] is Timestamp ? d['lokasi_diperbarui'] : null,
      ratingRata2: (d['rating_rata2'] ?? 0.0).toDouble(),
      jumlahUlasan: (d['jumlah_ulasan'] ?? 0).toInt(),
    );
  }
}

class PemesananModel {
  final String idPemesanan, idPelanggan, idKategori, namaKategori, namaPelanggan;
  final String deskripsiKerusakan, alamatLengkap, statusPesanan;
  final String? idTeknisi, namaTeknisi, idTeknisiDitawari, alasanBatal;
  final List<String> foto, daftarDitolak;
  final GeoPoint lokasiGps;
  final int estimasiMin, estimasiMaks;
  final Timestamp? tawaranKedaluwarsa, tanggal;

  PemesananModel({
    required this.idPemesanan,
    required this.idPelanggan,
    required this.idKategori,
    required this.namaKategori,
    required this.namaPelanggan,
    required this.deskripsiKerusakan,
    required this.alamatLengkap,
    required this.statusPesanan,
    required this.lokasiGps,
    required this.estimasiMin,
    required this.estimasiMaks,
    this.idTeknisi,
    this.namaTeknisi,
    this.idTeknisiDitawari,
    this.alasanBatal,
    this.foto = const [],
    this.daftarDitolak = const [],
    this.tawaranKedaluwarsa,
    this.tanggal,
  });

  factory PemesananModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return PemesananModel(
      idPemesanan: doc.id,
      idPelanggan: d['id_pelanggan'] ?? '',
      idTeknisi: d['id_teknisi'],
      idKategori: d['id_kategori'] ?? '',
      namaKategori: d['nama_kategori'] ?? d['id_kategori'] ?? '',
      namaPelanggan: d['nama_pelanggan'] ?? 'Pelanggan ServisIn',
      namaTeknisi: d['nama_teknisi'],
      deskripsiKerusakan: d['deskripsi_kerusakan'] ?? '',
      foto: List<String>.from(d['foto'] ?? []),
      lokasiGps: d['lokasi_gps'] is GeoPoint ? d['lokasi_gps'] : const GeoPoint(-7.75823, 110.37914),
      alamatLengkap: d['alamat_lengkap'] ?? '',
      statusPesanan: d['status_pesanan'] ?? 'searching',
      estimasiMin: (d['estimasi_min'] ?? 0).toInt(),
      estimasiMaks: (d['estimasi_maks'] ?? 0).toInt(),
      idTeknisiDitawari: d['id_teknisi_ditawari'],
      tawaranKedaluwarsa: d['tawaran_kedaluwarsa'],
      daftarDitolak: List<String>.from(d['daftar_ditolak'] ?? []),
      alasanBatal: d['alasan_batal'],
      tanggal: d['tanggal'],
    );
  }
}