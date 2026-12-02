import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../auth/session_controller.dart';
import 'review_repository.dart';

class ReviewPage extends StatefulWidget {
  final String orderId, idTeknisi, namaTeknisi, namaKategori;
  const ReviewPage({
    super.key,
    required this.orderId,
    required this.idTeknisi,
    required this.namaTeknisi,
    required this.namaKategori,
  });

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final _repo = ReviewRepository();
  final _komentarCtrl = TextEditingController();
  int _rating = 5;
  bool _sending = false;

  Future<void> _kirim() async {
    setState(() => _sending = true);
    try {
      final s = context.read<SessionController>();
      await _repo.simpanUlasan(
        idPemesanan: widget.orderId,
        uidPelanggan: s.currentUid!,
        namaPelanggan: s.pelanggan?.nama ?? 'Pelanggan',
        uidTeknisi: widget.idTeknisi,
        nilaiRating: _rating,
        komentar: _komentarCtrl.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ulasan pesanan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Bagaimana layanan teknisi?', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: appCardDecoration(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.namaTeknisi, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(widget.namaKategori, style: const TextStyle(fontSize: 14)),
              ]),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: appCardDecoration(),
              child: Column(children: [
                const Text('Beri rating', style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final v = i + 1;
                    return IconButton(
                      icon: Icon(v <= _rating ? Icons.star : Icons.star_border, color: Colors.amber, size: 36),
                      onPressed: () => setState(() => _rating = v),
                    );
                  }),
                ),
                Text('$_rating dari 5 bintang', style: const TextStyle(color: AppColors.warningText, fontWeight: FontWeight.w600)),
              ]),
            ),
            const SizedBox(height: 16),
            TextField(controller: _komentarCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Komentar (opsional)')),
            const SizedBox(height: 22),
            ElevatedButton(onPressed: _sending ? null : _kirim, child: Text(_sending ? 'Mengirim...' : 'Kirim ulasan')),
          ],
        ),
      ),
    );
  }
}