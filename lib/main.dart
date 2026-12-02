import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/theme.dart';
import 'core/router.dart';
import 'features/auth/session_controller.dart';
import 'features/mitra_status/status_controller.dart';
import 'features/auth/login_page.dart';
import 'features/admin/admin_login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionController()),
        ChangeNotifierProvider(create: (_) => MitraStatusController()),
      ],
      child: const ServisInApp(),
    ),
  );
}

class ServisInApp extends StatelessWidget {
  const ServisInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ServisIn - Aggregator Teknisi Lokal',
      debugShowCheckedModeBanner: false,
      theme: buildServisInTheme(),
      onGenerateRoute: AppRouter.onGenerateRoute,
      home: kIsWeb ? const AdminLoginPage() : const RolePortalSelectorPage(),
    );
  }
}

class RolePortalSelectorPage extends StatelessWidget {
  const RolePortalSelectorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
                alignment: Alignment.center,
                child: const Text('S', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              Text('ServisIn', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 6),
              const Text('Teknisi lokal, solusi andal.'),
              const SizedBox(height: 36),
              ElevatedButton.icon(
                icon: const Icon(Icons.person_outline),
                label: const Text('Masuk sebagai Pelanggan'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage(role: 'pelanggan'))),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.build_outlined, color: AppColors.primary),
                label: const Text('Masuk sebagai Mitra Teknisi',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary)),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage(role: 'mitra'))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}