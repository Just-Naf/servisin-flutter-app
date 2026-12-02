import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme.dart';
import 'monitoring/monitoring_page.dart';
import 'master/category_pages.dart';
import 'kyc/kyc_admin_pages.dart';
import 'master/settings_and_profile_page.dart';

class AdminShellPage extends StatefulWidget {
  final String adminUid;
  const AdminShellPage({super.key, required this.adminUid});

  @override
  State<AdminShellPage> createState() => _AdminShellPageState();
}

class _AdminShellPageState extends State<AdminShellPage> {
  int _menu = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('admin').doc(widget.adminUid).snapshots(),
      builder: (context, snap) {
        final adminData = snap.hasData && snap.data!.exists
            ? snap.data!.data() as Map<String, dynamic>
            : {'nama': 'Administrator', 'email': 'admin@servisin.id', 'level_akses': 'super_admin'};

        final pages = [
          AdminMonitoringDashboardPage(adminData: adminData, onNavigateMenu: (i) => setState(() => _menu = i)),
          AdminCategoryListPage(adminUid: widget.adminUid),
          AdminKycListPage(adminUid: widget.adminUid),
          AdminProfileAndSettingsPage(adminUid: widget.adminUid, adminData: adminData),
        ];

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: const BoxDecoration(color: AppColors.surface, border: Border(bottom: BorderSide(color: AppColors.border))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                        alignment: Alignment.center,
                        child: const Text('S', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 10),
                      const Text('ServisIn', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 10),
                      statusPill('Admin web', bg: AppColors.primary.withOpacity(0.1), fg: AppColors.primary),
                    ]),
                    Text('${adminData['nama']} (${adminData['level_akses']})', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 230,
                      color: AppColors.surface,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _item(0, Icons.home_outlined, 'Dasbor'),
                          _item(1, Icons.grid_view_outlined, 'Kategori jasa'),
                          _item(2, Icons.verified_user_outlined, 'Verifikasi teknisi'),
                          _item(3, Icons.person_outline, 'Profil & Pengaturan'),
                        ],
                      ),
                    ),
                    const VerticalDivider(width: 1, color: AppColors.border),
                    Expanded(child: pages[_menu]),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _item(int i, IconData icon, String label) {
    final active = _menu == i;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(color: active ? AppColors.primary.withOpacity(0.1) : Colors.transparent, borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: active ? AppColors.primary : AppColors.textSecondary, size: 20),
        title: Text(label, style: TextStyle(fontSize: 15, fontWeight: active ? FontWeight.w600 : FontWeight.normal, color: active ? AppColors.primary : AppColors.textPrimary)),
        onTap: () => setState(() => _menu = i),
      ),
    );
  }
}