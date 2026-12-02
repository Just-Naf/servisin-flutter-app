import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AppFormatters {
  static String formatRupiah(num nominal) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(nominal);
  }

  static String formatTanggalWIB(Timestamp? timestamp) {
    if (timestamp == null) return '-';
    final dt = timestamp.toDate().toUtc().add(const Duration(hours: 7));
    return DateFormat('dd MMM yyyy · HH.mm', 'id_ID').format(dt);
  }

  static String labelStatusPesanan(String status) {
    switch (status) {
      case 'searching': return 'Mencari Teknisi';
      case 'accepted': return 'Teknisi Ditemukan';
      case 'on_the_way': return 'Dalam Perjalanan';
      case 'in_progress': return 'Dalam Pengerjaan';
      case 'waiting_payment': return 'Menunggu Pembayaran';
      case 'completed': return 'Selesai';
      case 'cancelled': return 'Dibatalkan';
      case 'unmatched': return 'Teknisi Tidak Ditemukan';
      default: return status;
    }
  }
}