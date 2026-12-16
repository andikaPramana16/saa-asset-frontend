import 'package:flutter/material.dart';

import 'package:saa_asset_management_frontend/screens/admin/admin_screen.dart';
import 'package:saa_asset_management_frontend/screens/auth/login_screen.dart';
import 'package:saa_asset_management_frontend/screens/owner/owner_screen.dart';

/// Sementara, sebelum semua tampilan peran jadi: halaman awal dipilih lewat
/// `flutter run --dart-define=PERAN=admin` (atau `login`). Tanpa parameter = tampilan owner.
/// Setelah semua tampilan siap, awalnya selalu halaman login dan peran datang dari hasil login.
const _peran = String.fromEnvironment('PERAN', defaultValue: 'owner');

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAA Asset Management',
      debugShowCheckedModeBanner: false,

      home: switch (_peran) {
        'admin' => const AdminScreen(),
        'login' => const LoginScreen(),
        _ => const OwnerScreen(),
      },
    );
  }
}
