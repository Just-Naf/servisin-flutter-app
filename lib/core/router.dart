import 'package:flutter/material.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/auth/profile_page.dart';
import '../features/order/home_pelanggan_page.dart';
import '../features/order/search_technician_page.dart';
import '../features/order/order_form_page.dart';
import '../features/order/order_list_page.dart';
import '../features/order/order_tracking_page.dart';
import '../features/matchmaking/mitra_dashboard_page.dart';
import '../features/matchmaking/incoming_orders_page.dart';
import '../features/billing/bill_detail_page.dart';
import '../features/review/mitra_reviews_page.dart';
import '../features/admin/admin_login_page.dart';
import '../features/admin/admin_shell_page.dart';

class AppRoutes {
  static const loginPelanggan = '/pelanggan/masuk';
  static const daftarPelanggan = '/pelanggan/daftar';
  static const berandaPelanggan = '/pelanggan/beranda';
  static const cariTeknisi = '/pelanggan/cari-teknisi';
  static const buatPesanan = '/pelanggan/buat-pesanan';
  static const pesananPelanggan = '/pelanggan/pesanan';
  static const detailPesananPelanggan = '/pelanggan/detail-pesanan';
  static const profilPelanggan = '/pelanggan/profil';

  static const loginMitra = '/mitra/masuk';
  static const daftarMitra = '/mitra/daftar';
  static const dasborMitra = '/mitra/dasbor';
  static const pesananMitra = '/mitra/pesanan';
  static const detailPesananMitra = '/mitra/detail-pesanan';
  static const ulasanMitra = '/mitra/ulasan';
  static const profilMitra = '/mitra/profil';

  static const tagihan = '/tagihan';
  static const loginAdmin = '/admin/masuk';
  static const dasborAdmin = '/admin/dasbor';
}

class AppRouter {
  /// Pengalihan beranda berdasarkan peran pengguna (Proses 1.4 & Tabel 3.126 DPPL)
  static Widget buatRouter(String peran, {String? adminUid}) {
    switch (peran) {
      case 'pelanggan': return const HomePelangganPage();
      case 'mitra': return const MitraDashboardPage();
      case 'admin': return AdminShellPage(adminUid: adminUid ?? 'ADM001');
      default: return const LoginPage(role: 'pelanggan');
    }
  }

  static void arahkanBeranda(BuildContext context, {required String peran, String? adminUid}) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => buatRouter(peran, adminUid: adminUid)),
          (_) => false,
    );
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.loginPelanggan: return MaterialPageRoute(builder: (_) => const LoginPage(role: 'pelanggan'));
      case AppRoutes.daftarPelanggan: return MaterialPageRoute(builder: (_) => const RegisterPage(role: 'pelanggan'));
      case AppRoutes.berandaPelanggan: return MaterialPageRoute(builder: (_) => const HomePelangganPage());
      case AppRoutes.cariTeknisi: return MaterialPageRoute(builder: (_) => const SearchTechnicianPage());
      case AppRoutes.buatPesanan: return MaterialPageRoute(builder: (_) => const OrderFormPage());
      case AppRoutes.pesananPelanggan: return MaterialPageRoute(builder: (_) => const OrderListPage());
      case AppRoutes.detailPesananPelanggan:
        return MaterialPageRoute(builder: (_) => OrderTrackingPage(orderId: settings.arguments as String));
      case AppRoutes.profilPelanggan: return MaterialPageRoute(builder: (_) => const ProfilePage(role: 'pelanggan'));
      case AppRoutes.loginMitra: return MaterialPageRoute(builder: (_) => const LoginPage(role: 'mitra'));
      case AppRoutes.daftarMitra: return MaterialPageRoute(builder: (_) => const RegisterPage(role: 'mitra'));
      case AppRoutes.dasborMitra: return MaterialPageRoute(builder: (_) => const MitraDashboardPage());
      case AppRoutes.pesananMitra: return MaterialPageRoute(builder: (_) => const MitraOrderListPage());
      case AppRoutes.detailPesananMitra:
        return MaterialPageRoute(builder: (_) => MitraOrderDetailAndStatusPage(orderId: settings.arguments as String));
      case AppRoutes.ulasanMitra: return MaterialPageRoute(builder: (_) => const MitraReviewsPage());
      case AppRoutes.profilMitra: return MaterialPageRoute(builder: (_) => const ProfilePage(role: 'mitra'));
      case AppRoutes.tagihan:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => BillDetailPage(orderId: args['orderId'] as String, isMitra: args['isMitra'] as bool),
        );
      case AppRoutes.loginAdmin: return MaterialPageRoute(builder: (_) => const AdminLoginPage());
      case AppRoutes.dasborAdmin:
        return MaterialPageRoute(builder: (_) => AdminShellPage(adminUid: (settings.arguments as String?) ?? 'ADM001'));
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(body: Center(child: Text('Rute "${settings.name}" tidak tersedia.'))),
        );
    }
  }
}