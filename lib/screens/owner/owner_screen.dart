import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/models/lahan.dart';
import 'package:saa_asset_management_frontend/screens/owner/daftar_lahan_view.dart';
import 'package:saa_asset_management_frontend/screens/owner/daftar_tim_lapangan_view.dart';
import 'package:saa_asset_management_frontend/screens/owner/detil_lahan_view.dart';
import 'package:saa_asset_management_frontend/screens/owner/mitra_bisnis_view.dart';
import 'package:saa_asset_management_frontend/screens/owner/inventaris_lahan_view.dart';
import 'package:saa_asset_management_frontend/screens/owner/log_aktivitas_view.dart';
import 'package:saa_asset_management_frontend/screens/owner/laporan_aliran_logistik_view.dart';
import 'package:saa_asset_management_frontend/screens/owner/laporan_inventaris_view.dart';
import 'package:saa_asset_management_frontend/screens/owner/laporan_pemeliharaan_view.dart';
import 'package:saa_asset_management_frontend/screens/owner/laporan_kendala_view.dart';
import 'package:saa_asset_management_frontend/widgets/app_sidebar.dart';
import 'package:saa_asset_management_frontend/widgets/app_top_bar.dart';

/// Tampilan owner (pemilik).
class OwnerScreen extends StatefulWidget {
  const OwnerScreen({super.key});

  @override
  State<OwnerScreen> createState() => _OwnerScreenState();
}

class _OwnerScreenState extends State<OwnerScreen> {
  static const _menu = [
    ItemMenu(index: 0, title: 'Dasbor', iconPath: 'assets/icons/ic_dashboard.svg'),
    ItemMenu(index: 1, title: 'Daftar Lahan', iconPath: 'assets/icons/ic_lahan.svg'),
    ItemMenu(index: 2, title: 'Tim Lapangan', iconPath: 'assets/icons/ic_tim.svg'),
    ItemMenu(index: 3, title: 'Mitra Bisnis', iconPath: 'assets/icons/ic_mitra.svg'),
    ItemMenu(
      index: 4,
      title: 'Laporan',
      iconPath: 'assets/icons/ic_laporan.svg',
      subMenus: [
        SubMenu(1, 'Aliran Logistik'),
        SubMenu(2, 'Inventaris'),
        SubMenu(3, 'Kondisi Aset'),
        SubMenu(4, 'Kendala'),
      ],
    ),
  ];

  int _selectedIndex = 0;
  int _selectedSubIndex = 0;
  final Set<String> _expandedMenus = {};
  Lahan? _selectedLahan;
  bool _isInventarisMode = false;
  bool _isLogAktivitasMode = false;

  void _onMenuTap(ItemMenu item) {
    setState(() {
      if (item.subMenus.isEmpty) {
        _selectedIndex = item.index;
        _expandedMenus.clear();
        _selectedLahan = null;
      } else {
        if (_selectedIndex != item.index) _selectedSubIndex = item.subMenus.first.subIndex;
        _selectedIndex = item.index;
        if (!_expandedMenus.remove(item.title)) _expandedMenus.add(item.title);
      }
      _isInventarisMode = false;
      _isLogAktivitasMode = false;
    });
  }

  void _onSubMenuTap(ItemMenu parent, SubMenu sub) {
    setState(() {
      _selectedIndex = parent.index;
      _selectedSubIndex = sub.subIndex;
      _selectedLahan = null;
      _isInventarisMode = false;
      _isLogAktivitasMode = false;
    });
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
            selectedSubIndex: _selectedSubIndex,
            expandedMenus: _expandedMenus,
            onMenuTap: _onMenuTap,
            onSubMenuTap: _onSubMenuTap,
          ),
          Expanded(
            child: Column(
              children: [
                const AppTopBar(namaUser: 'John Doe', peran: 'Pemilik'),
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
        return Center(child: Text('Halaman Dasbor', style: AppTextStyles.heading2));
      case 1:
        if (_isInventarisMode && _selectedLahan != null) {
          return InventarisLahanView(lahan: _selectedLahan!);
        } else if (_isLogAktivitasMode && _selectedLahan != null) {
          return LogAktivitasView(lahan: _selectedLahan!);
        } else if (_selectedLahan != null) {
          return DetilLahanView(
            lahan: _selectedLahan!,
            onInventarisTapped: () {
              setState(() {
                _isInventarisMode = true;
              });
            },
            onLogAktivitasTapped: () {
              setState(() {
                _isLogAktivitasMode = true;
              });
            },
          );
        } else {
          return DaftarLahanView(
            onLahanTapped: (lahan) {
              setState(() {
                _selectedLahan = lahan;
              });
            },
          );
        }
      case 2:
        return DaftarTimLapanganView();
      case 3:
        return MitraBisnisView();
      case 4:
        switch (_selectedSubIndex) {
          case 1:
            return const LaporanAliranLogistikView();
          case 2:
            return const LaporanInventarisView();
          case 3:
            return LaporanPemeliharaanView();
          case 4:
            return const LaporanKendalaView();
          default:
            return Center(child: Text('Pilih Sub-Menu Laporan', style: AppTextStyles.heading2));
        }
      default:
        return Center(child: Text('Halaman Belum Tersedia', style: AppTextStyles.heading2));
    }
  }
}
