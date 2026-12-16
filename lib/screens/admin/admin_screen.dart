import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/screens/admin/manajemen_kemitraan_view.dart';
import 'package:saa_asset_management_frontend/screens/admin/manajemen_lahan_view.dart';
import 'package:saa_asset_management_frontend/screens/admin/manajemen_pengguna_view.dart';
import 'package:saa_asset_management_frontend/screens/admin/pengaturan_akun_view.dart';
import 'package:saa_asset_management_frontend/screens/auth/login_screen.dart';
import 'package:saa_asset_management_frontend/widgets/app_sidebar.dart';
import 'package:saa_asset_management_frontend/widgets/app_top_bar.dart';

/// Tampilan admin: kerangka (sidebar, top bar, area konten di kanan) sama dengan owner,
/// hanya menunya berbeda.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  // Ikon memakai yang sudah ada (sama dengan owner); diganti nanti kalau desain ikon baru siap.
  static const _menu = [
    ItemMenu(
      index: 0,
      title: 'Manajemen Pengguna',
      iconPath: 'assets/icons/ic_tim.svg',
    ),
    ItemMenu(
      index: 1,
      title: 'Manajemen Lahan',
      iconPath: 'assets/icons/ic_lahan.svg',
    ),
    ItemMenu(
      index: 2,
      title: 'Manajemen Kemitraan',
      iconPath: 'assets/icons/ic_mitra.svg',
    ),
  ];

  // Pengaturan Akun tidak ada di sidebar; dibuka dari tombol profil di top bar.
  static const _indexPengaturanAkun = 3;

  int _selectedIndex = 0;

  void _onMenuTap(ItemMenu item) => setState(() => _selectedIndex = item.index);

  /// Sesi belum disimpan di mana pun, jadi keluar cukup kembali ke halaman login.
  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteGreen,
      body: Row(
        children: [
          AppSidebar(
            menu: _menu,
            selectedIndex: _selectedIndex,
            onMenuTap: _onMenuTap,
            onSubMenuTap: (_, _) {},
            onLogout: _logout,
          ),
          Expanded(
            child: Column(
              children: [
                AppTopBar(
                  namaUser: 'Admin',
                  peran: 'Admin',
                  onProfilTap: () =>
                      setState(() => _selectedIndex = _indexPengaturanAkun),
                ),
                Expanded(child: _buildMainContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    switch (_selectedIndex) {
      case 0:
        return const ManajemenPenggunaView();
      case 1:
        return const ManajemenLahanView();
      case 2:
        return const ManajemenKemitraanView();
      case _indexPengaturanAkun:
        return const PengaturanAkunView();
      default:
        return Center(
          child: Text('Halaman Belum Tersedia', style: AppTextStyles.heading2),
        );
    }
  }
}
