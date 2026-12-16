import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';

/// Kerangka halaman Login / Lupa Password: panel hijau bermerek di kiri (disembunyikan di layar
/// sempit) dan kartu putih berisi formulir di kanan, dengan warna dan font yang sama dengan owner.
class AuthLayout extends StatelessWidget {
  final String judul;
  final String? subjudul;
  final Widget child;

  const AuthLayout({super.key, required this.judul, this.subjudul, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteGreen,
      body: LayoutBuilder(builder: (context, c) {
        final panelTerlihat = c.maxWidth >= 900;

        return Row(
          children: [
            if (panelTerlihat)
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(gradient: AppColors.sidebarGradient),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/logo_saa.svg',
                        height: 96,
                        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                      ),
                      const SizedBox(height: 20),
                      Text('SAA Asset Management', style: AppTextStyles.heading2Bold.copyWith(color: Colors.white)),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [AppShadow.shadow1],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(judul, style: AppTextStyles.heading2Bold),
                          if (subjudul != null) ...[
                            const SizedBox(height: 8),
                            Text(subjudul!, style: AppTextStyles.body.copyWith(color: Colors.grey.shade600)),
                          ],
                          const SizedBox(height: 24),
                          child,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
