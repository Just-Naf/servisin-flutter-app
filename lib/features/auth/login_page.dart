import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/router.dart';
import 'auth_repository.dart';
import 'session_controller.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  final String role;
  const LoginPage({super.key, required this.role});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _repo = AuthRepository();
  bool _obscure = true;
  bool _loading = false;

  Future<void> _handleLogin() async {
    if (_emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email dan kata sandi wajib diisi.')));
      return;
    }
    setState(() => _loading = true);
    try {
      final uid = await _repo.loginDenganPeran(
        email: _emailCtrl.text,
        password: _passCtrl.text,
        role: widget.role,
      );
      if (!mounted) return;
      await context.read<SessionController>().muatSesi(uid, widget.role);
      if (!mounted) return;
      AppRouter.arahkanBeranda(context, peran: widget.role);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.dangerBg,
          content: Text(e.toString().replaceAll('Exception: ', ''), style: const TextStyle(color: AppColors.dangerText)),
        ),
      );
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
              const SizedBox(height: 16),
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
              Text(isMitra ? 'Akun mitra teknisi' : 'Teknisi lokal, solusi andal.',
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10)),
                        alignment: Alignment.center,
                        child: const Text('Masuk', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                            context, MaterialPageRoute(builder: (_) => RegisterPage(role: widget.role))),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          child: const Text('Daftar', style: TextStyle(color: AppColors.textSecondary)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(isMitra ? 'Masuk sebagai mitra' : 'Selamat datang kembali',
                  style: Theme.of(context).textTheme.headlineSmall),
              Text(isMitra ? 'Kelola pesanan dan tagihan layananmu.' : 'Masuk untuk melanjutkan pesananmu.',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 20),
              const Text('Email', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(hintText: isMitra ? 'mitra@email.com' : 'nama@email.com'),
              ),
              const SizedBox(height: 16),
              const Text('Kata sandi', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _passCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  hintText: 'Masukkan kata sandi',
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _loading ? null : _handleLogin,
                child: _loading
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(isMitra ? 'Masuk ke akun mitra' : 'Masuk ke akun'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (_) => RegisterPage(role: widget.role))),
                child: Text(isMitra ? 'Belum terdaftar? Daftar sebagai mitra' : 'Belum punya akun? Daftar',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}