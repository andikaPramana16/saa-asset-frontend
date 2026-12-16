import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';

/// Satu submenu di bawah menu yang bisa dibuka.
class SubMenu {
  final int subIndex;
  final String title;

  const SubMenu(this.subIndex, this.title);
}

/// Satu menu utama di sidebar. Kalau [subMenus] terisi, menu ini bisa dibuka-tutup.
class ItemMenu {
  final int index;
  final String title;
  final String iconPath;
  final List<SubMenu> subMenus;

  const ItemMenu({
    required this.index,
    required this.title,
    required this.iconPath,
    this.subMenus = const [],
  });
}

/// Sidebar yang dipakai semua tampilan (owner, admin, dst). Isi menunya diberikan dari luar;
/// state (menu mana yang aktif/terbuka) dipegang oleh halaman yang memakainya.
class AppSidebar extends StatelessWidget {
  final List<ItemMenu> menu;
  final int selectedIndex;
  final int selectedSubIndex;
  final Set<String> expandedMenus;
  final ValueChanged<ItemMenu> onMenuTap;
  final void Function(ItemMenu parent, SubMenu sub) onSubMenuTap;
  final VoidCallback? onLogout;

  const AppSidebar({
    super.key,
    required this.menu,
    required this.selectedIndex,
    this.selectedSubIndex = 0,
    this.expandedMenus = const {},
    required this.onMenuTap,
    required this.onSubMenuTap,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      decoration: const BoxDecoration(
        gradient: AppColors.sidebarGradient,
        border: Border(
          right: BorderSide(color: AppColors.whiteGreen, width: 2.0),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 40),

          SvgPicture.asset(
            'assets/icons/logo_saa.svg',
            height: 48,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
          const SizedBox(height: 12),
          Text(
            'SAA Asset Management',
            style: AppTextStyles.bodyBold.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 40),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final item in menu)
                    item.subMenus.isEmpty ? _buildMenuItem(item) : _buildExpandedMenuItem(item),
                ],
              ),
            ),
          ),

          _buildLogout(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildMenuItem(ItemMenu item) {
    final isActive = selectedIndex == item.index;

    return InkWell(
      onTap: () => onMenuTap(item),
      child: Container(
        margin: const EdgeInsets.only(left: 24, bottom: 8),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          color: isActive ? AppColors.whiteGreen : Colors.transparent,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            bottomLeft: Radius.circular(30),
          ),
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              item.iconPath,
              colorFilter: ColorFilter.mode(
                isActive ? AppColors.darkgreen : Colors.white,
                BlendMode.srcIn,
              ),
              width: 20,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                item.title,
                style: AppTextStyles.body.copyWith(
                  color: isActive ? AppColors.darkgreen : Colors.white,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedMenuItem(ItemMenu item) {
    final isExpanded = expandedMenus.contains(item.title);
    final isActive = selectedIndex == item.index;

    return Column(
      children: [
        InkWell(
          onTap: () => onMenuTap(item),
          child: Container(
            margin: const EdgeInsets.only(left: 24, bottom: 8),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            decoration: BoxDecoration(
              color: isActive ? AppColors.whiteGreen : Colors.transparent,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                bottomLeft: Radius.circular(30),
              ),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  item.iconPath,
                  colorFilter: ColorFilter.mode(
                    isActive ? AppColors.darkgreen : Colors.white,
                    BlendMode.srcIn,
                  ),
                  width: 20,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    item.title,
                    style: AppTextStyles.body.copyWith(
                      color: isActive ? AppColors.darkgreen : AppColors.white,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
                Icon(
                  isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: isActive ? AppColors.darkgreen : AppColors.white,
                ),
              ],
            ),
          ),
        ),

        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: 60, top: 4, bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final sub in item.subMenus) _buildSubMenuItem(item, sub),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSubMenuItem(ItemMenu parent, SubMenu sub) {
    final isSubActive = selectedIndex == parent.index && selectedSubIndex == sub.subIndex;

    return InkWell(
      onTap: () => onSubMenuTap(parent, sub),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          sub.title,
          style: AppTextStyles.body.copyWith(
            color: isSubActive ? AppColors.white : Colors.white70,
            fontWeight: isSubActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildLogout() {
    return InkWell(
      onTap: onLogout,
      child: Container(
        margin: const EdgeInsets.only(left: 24, bottom: 8),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        child: Row(
          children: [
            SvgPicture.asset(
              'assets/icons/ic_logout.svg',
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              width: 20,
            ),
            const SizedBox(width: 16),
            Text('Log out', style: AppTextStyles.body.copyWith(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
