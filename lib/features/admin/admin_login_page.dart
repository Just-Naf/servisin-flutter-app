import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../auth/auth_repository.dart';
import 'admin_shell_page.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _login() async {
    setState(() => _loading = true);
    try {
      final uid = await AuthRepository().loginDenganPeran(
        email: _emailCtrl.text,
        password: _passCtrl.text,
        role: 'admin',
      );
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AdminShellPage(adminUid: uid)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(28),
          decoration: appCardDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(alignment: Alignment.centerLeft, child: statusPill('AKUN ADMIN', bg: AppColors.primary.withOpacity(0.1), fg: AppColors.primary)),
              const SizedBox(height: 12),
              Text('Masuk ke panel admin', style: Theme.of(context).textTheme.headlineSmall),
              const Text('Kelola kategori jasa dan verifikasi mitra.', style: TextStyle(fontSize: 14)),
              const SizedBox(height: 20),
              TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 14),
              TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Kata sandi')),
              const SizedBox(height: 22),
              ElevatedButton(onPressed: _loading ? null : _login, child: Text(_loading ? 'Memeriksa...' : 'Masuk sebagai admin')),
            ],
          ),
        ),
      ),
    );
  }
}