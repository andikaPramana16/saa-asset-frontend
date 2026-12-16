import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/widgets/admin_ui.dart';

/// Pengaturan akun admin: profil dan keamanan. Belum terhubung: butuh login (untuk tahu siapa
/// yang sedang masuk) dan endpoint backend; lihat catatan di layar.
class PengaturanAkunView extends StatefulWidget {
  const PengaturanAkunView({super.key});

  @override
  State<PengaturanAkunView> createState() => _PengaturanAkunViewState();
}

class _PengaturanAkunViewState extends State<PengaturanAkunView> {
  bool _sembunyikan = true;

  Widget _kolomPassword(String label) {
    return TextField(
      obscureText: _sembunyikan,
      decoration: dekorInput(
        label,
        akhiran: IconButton(
          icon: Icon(_sembunyikan ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
          onPressed: () => setState(() => _sembunyikan = !_sembunyikan),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.whiteGreen,
      padding: const EdgeInsets.only(left: 32, right: 32, bottom: 32, top: 16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pengaturan Akun', style: AppTextStyles.heading3Bold),
            const SizedBox(height: 24),

            const CatatanBackend(
              judul: 'Belum terhubung',
              butir: [
                'Data akun terisi setelah login jadi (sekarang belum diketahui siapa yang sedang masuk).',
                'Ubah foto/nama: PUT /user/:id mewajibkan unggah foto profil dan KTP, dan tidak bisa mengubah email.',
                'Ubah password: belum ada endpoint (butuh password lama dan baru).',
              ],
            ),
            const SizedBox(height: 16),

            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                children: [
                  KartuPutih(
                    judul: 'Profil Pengguna',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 32,
                              backgroundColor: AppColors.whiteGreen,
                              child: const Icon(Icons.person_outline, color: AppColors.darkgreen, size: 32),
                            ),
                            const SizedBox(width: 16),
                            const OutlinedButton(onPressed: null, child: Text('Ubah foto profil')),
                          ],
                        ),
                        const SizedBox(height: 20),
                        TextField(decoration: dekorInput('Nama lengkap')),
                        const SizedBox(height: 16),
                        TextField(keyboardType: TextInputType.emailAddress, decoration: dekorInput('Alamat email')),
                        const SizedBox(height: 20),
                        const Align(
                          alignment: Alignment.centerRight,
                          child: TombolHijau(label: 'Simpan Perubahan', petunjuk: 'Menunggu login dan backend'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  KartuPutih(
                    judul: 'Keamanan',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _kolomPassword('Password lama'),
                        const SizedBox(height: 16),
                        _kolomPassword('Password baru'),
                        const SizedBox(height: 16),
                        _kolomPassword('Konfirmasi password baru'),
                        const SizedBox(height: 20),
                        const Align(
                          alignment: Alignment.centerRight,
                          child: TombolHijau(label: 'Ubah Password', petunjuk: 'Menunggu endpoint backend'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
