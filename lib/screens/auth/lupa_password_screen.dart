import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/screens/auth/auth_layout.dart';
import 'package:saa_asset_management_frontend/widgets/admin_ui.dart';

/// Tampilan lupa password. Belum berfungsi: backend belum punya endpoint untuk ini.
class LupaPasswordScreen extends StatelessWidget {
  const LupaPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      judul: 'Lupa Password',
      subjudul: 'Masukkan email akun Anda untuk mengatur ulang password.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(keyboardType: TextInputType.emailAddress, decoration: dekorInput('Email terdaftar')),
          const SizedBox(height: 16),

          const CatatanBackend(
            judul: 'Belum berfungsi',
            butir: [
              'Backend belum punya endpoint lupa/reset password dan pengiriman email.',
              'Perlu diputuskan: tautan reset lewat email, atau reset oleh admin.',
            ],
          ),
          const SizedBox(height: 16),

          const SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: null, child: Text('Kirim Tautan Reset')),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Kembali ke login'),
            ),
          ),
        ],
      ),
    );
  }
}
