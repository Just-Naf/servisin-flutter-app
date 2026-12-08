# ServisIn — Platform Aggregator Jasa Teknisi Lokal Berbasis Mobile

**ServisIn** adalah aplikasi mobile berbasis **Flutter** dan **Firebase Cloud Firestore** yang mempertemukan masyarakat dengan mitra teknisi perbaikan rumah tangga terdekat secara *real-time*. Sistem ini dirancang untuk mempermudah pencarian teknisi terpercaya dengan transparansi estimasi biaya, pelacakan progres pengerjaan, serta pemantauan operasional terpusat melalui panel administrator.

---

## Daftar Isi
1. [Fitur Utama Sistem](#fitur-utama-sistem)
2. [Teknologi yang Digunakan](#teknologi-yang-digunakan)
3. [Struktur Direktori Proyek](#struktur-direktori-proyek)
4. [Panduan Instalasi & Konfigurasi](#panduan-instalasi--konfigurasi)
5. [User Manual (Panduan Penggunaan)](#user-manual-panduan-penggunaan)
6. [Tim Pengembang](#tim-pengembang)

---

## Fitur Utama Sistem

Aplikasi ServisIn mengintegrasikan tiga hak akses pengguna dalam satu ekosistem database *real-time*:

* **Autentikasi Multi-Peran:** Pendaftaran dan masuk terpisah untuk **Pelanggan**, **Mitra Teknisi**, dan **Admin**.
* **Pencarian & Matchmaking Otomatis (Radius 10 km):** Pencocokan pesanan dengan teknisi aktif terdekat berdasarkan keahlian dan jarak geografis menggunakan rumus **Haversine** serta indeks **Geohash**.
* **Penentuan Lokasi Interaktif:** Integrasi peta **OpenStreetMap** dan **Nominatim API** untuk memilih titik lokasi perbaikan serta mengubah koordinat menjadi alamat lengkap secara otomatis.
* **Pelacakan Status 5 Tahap:** Pembaruan status pesanan secara langsung mulai dari *Mencari Teknisi*, *Teknisi Ditemukan*, *Teknisi Menuju Lokasi*, *Sedang Dikerjakan*, hingga *Selesai*.
* **Verifikasi Identitas Teknisi (KYC):** Unggah dokumen KTP pada pendaftaran mitra dengan kompresi otomatis ke format Base64 untuk divalidasi oleh Admin.
* **Rincian Tagihan & Ulasan:** Pembuatan nota biaya jasa dan suku cadang oleh teknisi, konfirmasi pembayaran tunai, serta pemberian rating bintang 1–5 oleh pelanggan.
* **Dashboard Admin Web:** Pemantauan statistik transaksi, verifikasi akun mitra baru, dan pengelolaan kategori layanan servis.

---

## Teknologi yang Digunakan

* **Framework Mobile:** Flutter (Dart)
* **Backend & Database:** Firebase Cloud Firestore (NoSQL Real-time Database)
* **Autentikasi:** Firebase Authentication
* **Layanan Peta & Geocoding:** OpenStreetMap (`flutter_map`) & Nominatim API
* **State Management:** Provider
* **Platform Target:** Android (Kotlin) & Web (Admin Dashboard)

---

## Struktur Direktori Proyek

```text
servisin/
├── android/                  # Konfigurasi native Android & Gradle
├── lib/
│   ├── core/                 # Tema aplikasi, konstanta, utilitas Haversine & Geohash
│   ├── features/
│   │   ├── admin/            # Halaman dashboard admin, verifikasi KYC, & kategori
│   │   ├── auth/             # Halaman login, registrasi pelanggan & mitra teknisi
│   │   ├── customer/         # Beranda pelanggan, pemesanan, peta, & riwayat
│   │   ├── matchmaking/      # Logika pencarian & penyaringan kandidat teknisi
│   │   └── technician/       # Dasbor mitra, sakelar status online, & tagihan
│   ├── models/               # Model data Firestore (User, Mitra, Order, Kategori)
│   ├── repositories/         # Layanan akses baca/tulis ke Cloud Firestore
│   ├── firebase_options.dart # Konfigurasi koneksi proyek Firebase
│   └── main.dart             # Titik masuk utama aplikasi
├── firestore.rules           # Aturan keamanan akses database Firestore
├── pubspec.yaml              # Daftar pustaka dan dependensi Flutter
└── README.md                 # Dokumentasi proyek dan panduan pengguna