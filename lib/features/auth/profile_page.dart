import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../main.dart';
import 'auth_repository.dart';
import 'profile_repository.dart';
import 'session_controller.dart';
import '../review/mitra_reviews_page.dart';

class ProfilePage extends StatelessWidget {
  final String role;
  const ProfilePage({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SessionController>();
    final isMitra = role == 'mitra';
    final nama = isMitra ? (s.mitra?.nama ?? '-') : (s.pelanggan?.nama ?? '-');
    final email = isMitra ? (s.mitra?.email ?? '-') : (s.pelanggan?.email ?? '-');
    final noHp = isMitra ? (s.mitra?.noHp ?? '-') : (s.pelanggan?.noHp ?? '-');
    final extra = isMitra ? (s.mitra?.keahlian.join(', ').toUpperCase() ?? '-') : (s.pelanggan?.alamat ?? '-');

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isMitra ? 'Profil mitra' : 'Profil saya', style: Theme.of(context).textTheme.headlineSmall),
              Text(isMitra ? 'Informasi akun mitra teknisi.' : 'Informasi akun pelanggan ServisIn.',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child: Text(nama.isNotEmpty ? nama[0].toUpperCase() : 'U',
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(nama, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(email, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                          const SizedBox(height: 8),
                          if (isMitra)
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 18),
                                Text(' ${s.mitra?.ratingRata2.toStringAsFixed(1) ?? "0.0"}  ',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                statusPill(
                                  s.mitra?.statusKyc == 'verified' ? 'Terverifikasi' : 'Menunggu KYC',
                                  bg: AppColors.successBg,
                                  fg: AppColors.successText,
                                ),
                              ],
                            )
                          else
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white, foregroundColor: AppColors.primary, minimumSize: const Size(110, 36)),
                              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfilePage(role: role))),
                              child: const Text('Edit profil', style: TextStyle(fontSize: 14)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Informasi pribadi', style: Theme.of(context).textTheme.titleMedium),
                  if (isMitra)
                    TextButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfilePage(role: role))),
                      child: const Text('Edit profil', style: TextStyle(color: AppColors.primary)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: appCardDecoration(),
                child: Column(
                  children: [
                    _row(Icons.email_outlined, 'Email', email),
                    const Divider(height: 22),
                    _row(Icons.phone_outlined, 'Nomor HP', noHp),
                    const Divider(height: 22),
                    _row(isMitra ? Icons.build_outlined : Icons.location_on_outlined, isMitra ? 'Keahlian' : 'Alamat akun', extra),
                  ],
                ),
              ),
              if (isMitra) ...[
                const SizedBox(height: 14),
                Container(
                  decoration: appCardDecoration(),
                  child: ListTile(
                    leading: const Icon(Icons.reviews_outlined, color: AppColors.primary),
                    title: const Text('Ulasan pelanggan', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Lihat rating dan komentar.', style: TextStyle(fontSize: 14)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MitraReviewsPage())),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.dangerBg,
                  side: BorderSide.none,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.logout, color: AppColors.dangerText),
                label: const Text('Keluar dari akun',
                    style: TextStyle(color: AppColors.dangerText, fontSize: 16, fontWeight: FontWeight.w600)),
                onPressed: () async {
                  await AuthRepository().keluar();
                  if (!context.mounted) return;
                  context.read<SessionController>().bersihkanSesi();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const RolePortalSelectorPage()),
                        (_) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, String val) => Row(
    children: [
      Icon(icon, color: AppColors.primary, size: 22),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          Text(val, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ]),
      ),
    ],
  );
}

class EditProfilePage extends StatefulWidget {
  final String role;
  const EditProfilePage({super.key, required this.role});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _profileRepo = ProfileRepository();
  late TextEditingController _namaCtrl, _hpCtrl, _extraCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final s = context.read<SessionController>();
    final isMitra = widget.role == 'mitra';
    _namaCtrl = TextEditingController(text: isMitra ? s.mitra?.nama : s.pelanggan?.nama);
    _hpCtrl = TextEditingController(text: isMitra ? s.mitra?.noHp : s.pelanggan?.noHp);
    _extraCtrl = TextEditingController(text: isMitra ? s.mitra?.keahlian.join(', ') : s.pelanggan?.alamat);
  }

  Future<void> _simpan() async {
    final s = context.read<SessionController>();
    final uid = s.currentUid!;
    setState(() => _saving = true);
    try {
      if (widget.role == 'mitra') {
        await _profileRepo.simpanProfilMitra(uid: uid, nama: _namaCtrl.text, noHp: _hpCtrl.text);
      } else {
        await _profileRepo.simpanProfilPelanggan(
          uid: uid,
          nama: _namaCtrl.text,
          noHp: _hpCtrl.text,
          alamat: _extraCtrl.text,
        );
      }
      await s.muatSesi(uid, widget.role);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.read<SessionController>();
    final isMitra = widget.role == 'mitra';
    final email = isMitra ? (s.mitra?.email ?? '') : (s.pelanggan?.email ?? '');

    return Scaffold(
      appBar: AppBar(title: Text(isMitra ? 'Edit profil mitra' : 'Edit profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Nama lengkap', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(controller: _namaCtrl),
            const SizedBox(height: 14),
            const Text('Email akun (Terkunci)', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(controller: TextEditingController(text: email), enabled: false, decoration: const InputDecoration(fillColor: AppColors.background)),
            const SizedBox(height: 14),
            const Text('Nomor HP', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(controller: _hpCtrl, keyboardType: TextInputType.phone),
            const SizedBox(height: 14),
            Text(isMitra ? 'Keahlian (Perubahan memerlukan KYC ulang)' : 'Alamat', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(controller: _extraCtrl, enabled: !isMitra, maxLines: 2),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _saving ? null : _simpan, child: Text(_saving ? 'Menyimpan...' : 'Simpan perubahan')),
          ],
        ),
      ),
    );
  }
}