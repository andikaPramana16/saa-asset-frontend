import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';

/// Bilah atas yang dipakai semua tampilan: pencarian, notifikasi, dan nama + peran pengguna.
class AppTopBar extends StatelessWidget {
  final String namaUser;
  final String peran;

  /// Dipanggil saat area profil (avatar + nama) diklik; null berarti tidak bisa diklik.
  final VoidCallback? onProfilTap;

  const AppTopBar({
    super.key,
    required this.namaUser,
    required this.peran,
    this.onProfilTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      color: AppColors.whiteGreen,
      child: Row(
        children: [
          Container(
            width: 400,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [AppShadow.shadow1],
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search here',
                hintStyle: AppTextStyles.body.copyWith(
                  color: AppColors.darkgreen,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: SvgPicture.asset(
                    'assets/icons/ic_search.svg',
                    colorFilter: const ColorFilter.mode(
                      AppColors.darkgreen,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          const Spacer(),

          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.white,
              boxShadow: [AppShadow.shadow1],
            ),
            child: IconButton(
              icon: SvgPicture.asset(
                'assets/icons/ic_notif.svg',
                colorFilter: const ColorFilter.mode(
                  AppColors.darkgreen,
                  BlendMode.srcIn,
                ),
              ),
              onPressed: () {
                // Logic
              },
            ),
          ),

          const SizedBox(width: 24),

          InkWell(
            onTap: onProfilTap,
            borderRadius: BorderRadius.circular(32),
            mouseCursor: onProfilTap == null
                ? MouseCursor.defer
                : SystemMouseCursors.click,
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [AppShadow.shadow1],
                  ),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.white,
                    child: SvgPicture.asset(
                      'assets/icons/ic_profileavatar.svg',
                      colorFilter: const ColorFilter.mode(
                        AppColors.darkgreen,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      namaUser,
                      style: AppTextStyles.bodyBold.copyWith(
                        color: Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      peran,
                      style: AppTextStyles.body.copyWith(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
