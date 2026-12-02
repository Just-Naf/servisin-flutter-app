import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme.dart';
import 'auth_repository.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  final String role;
  const RegisterPage({super.key, required this.role});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _pengalamanCtrl = TextEditingController(text: '2');
  final _passCtrl = TextEditingController();
  final _labelKat = {'ac': 'Service AC', 'listrik': 'Perbaikan Kelistrikan', 'air': 'Perbaikan Saluran Air'};
  final Set<String> _keahlian = {'ac'};
  File? _fotoKtp;
  bool _obscure = true;
  bool _loading = false;
  final _repo = AuthRepository();

  Future<void> _pilihFotoKtp() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _fotoKtp = File(picked.path));
  }

  Future<void> _handleRegister() async {
    final isMitra = widget.role == 'mitra';
    if (_namaCtrl.text.trim().length < 2 || !_emailCtrl.text.contains('@') || _hpCtrl.text.trim().length < 10 || _passCtrl.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Periksa kelengkapan data (kata sandi minimal 8 karakter).')));
      return;
    }
    if (isMitra && (_keahlian.isEmpty || _fotoKtp == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mitra wajib memilih minimal 1 keahlian dan mengunggah foto KTP.')));
      return;
    }

    setState(() => _loading = true);
    try {
      if (isMitra) {
        await _repo.daftarMitra(
          nama: _namaCtrl.text,
          email: _emailCtrl.text,
          noHp: _hpCtrl.text,
          keahlian: _keahlian.toList(),
          pengalamanTahun: int.tryParse(_pengalamanCtrl.text) ?? 0,
          fotoKtp: _fotoKtp!,
          password: _passCtrl.text,
        );
      } else {
        await _repo.daftarPelanggan(
          nama: _namaCtrl.text,
          email: _emailCtrl.text,
          noHp: _hpCtrl.text,
          alamat: _alamatCtrl.text,
          password: _passCtrl.text,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.successBg,
          content: Text('Akun berhasil dibuat. Silakan masuk.', style: TextStyle(color: AppColors.successText)),
        ),
      );
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage(role: widget.role)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMitra = widget.role == 'mitra';
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(16)),
                  alignment: Alignment.center,
                  child: const Text('S', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
              Text('ServisIn', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
              Text(isMitra ? 'Daftar sebagai mitra teknisi' : 'Teknisi lokal, solusi andal.',
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                            context, MaterialPageRoute(builder: (_) => LoginPage(role: widget.role))),
                        child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            alignment: Alignment.center,
                            child: const Text('Masuk', style: TextStyle(color: AppColors.textSecondary))),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10)),
                        alignment: Alignment.center,
                        child: const Text('Daftar', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(isMitra ? 'Data mitra teknisi' : 'Buat akun pelanggan',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 14),
              const Text('Nama lengkap', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(controller: _namaCtrl, decoration: const InputDecoration(hintText: 'Masukkan nama')),
              const SizedBox(height: 12),
              const Text('Email', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(hintText: isMitra ? 'mitra@email.com' : 'nama@email.com'),
              ),
              const SizedBox(height: 12),
              const Text('Nomor HP', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(controller: _hpCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: '0812xxxx')),
              const SizedBox(height: 12),
              if (!isMitra) ...[
                const Text('Alamat', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(controller: _alamatCtrl, decoration: const InputDecoration(hintText: 'Jalan, nomor rumah, dan kota')),
              ] else ...[
                const Text('Kategori Keahlian (Pilih 1–3)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: _labelKat.entries.map((e) {
                    return FilterChip(
                      label: Text(e.value),
                      selected: _keahlian.contains(e.key),
                      onSelected: (v) => setState(() {
                        if (v) { _keahlian.add(e.key); } else if (_keahlian.length > 1) { _keahlian.remove(e.key); }
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                const Text('Pengalaman Kerja (Tahun)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(controller: _pengalamanCtrl, keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                const Text('Unggah Foto KTP (Maks. 300 KB)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  onPressed: _pilihFotoKtp,
                  icon: const Icon(Icons.badge_outlined),
                  label: Text(_fotoKtp == null ? 'Pilih Foto KTP dari Galeri' : 'Foto KTP Terpilih ✓'),
                ),
              ],
              const SizedBox(height: 12),
              const Text('Kata sandi', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _passCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  hintText: 'Minimal 8 karakter',
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              if (isMitra) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                  child: const Row(
                    children: [
                      Icon(Icons.verified_user_outlined, color: AppColors.primary),
                      SizedBox(width: 10),
                      Expanded(child: Text('Admin memverifikasi akun mitra sebelum kamu menerima pesanan.', style: TextStyle(fontSize: 14))),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: _loading ? null : _handleRegister,
                child: Text(_loading ? 'Menyimpan...' : (isMitra ? 'Daftar sebagai mitra' : 'Daftar')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}