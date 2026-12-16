import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/screens/admin/admin_screen.dart';
import 'package:saa_asset_management_frontend/screens/auth/auth_layout.dart';
import 'package:saa_asset_management_frontend/screens/auth/lupa_password_screen.dart';
import 'package:saa_asset_management_frontend/services/auth_service.dart';
import 'package:saa_asset_management_frontend/widgets/admin_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _kunci = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  bool _sembunyikan = true;
  bool _masuk = false;
  String? _galat;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_kunci.currentState!.validate()) return;

    setState(() {
      _masuk = true;
      _galat = null;
    });

    try {
      final hasil = await AuthService.login(_username.text.trim(), _password.text);
      if (!mounted) return;

      if (hasil.user.idRole == AuthService.peranAdmin) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AdminScreen()));
        return;
      }

      // Tampilan investor dan penanggung jawab belum dibuat.
      setState(() {
        _masuk = false;
        _galat = 'Login berhasil, tetapi tampilan untuk peran '
            '${AuthService.namaPeran(hasil.user.idRole)} belum tersedia.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _masuk = false;
        _galat = '$e'.replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      judul: 'Masuk',
      subjudul: 'Silakan masuk dengan akun Anda.',
      child: Form(
        key: _kunci,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _username,
              textInputAction: TextInputAction.next,
              decoration: dekorInput('Username'),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Username wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              obscureText: _sembunyikan,
              onFieldSubmitted: (_) => _login(),
              decoration: dekorInput(
                'Password',
                akhiran: IconButton(
                  icon: Icon(_sembunyikan ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                  onPressed: () => setState(() => _sembunyikan = !_sembunyikan),
                ),
              ),
              validator: (v) => (v ?? '').length < 8 ? 'Password minimal 8 karakter' : null,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LupaPasswordScreen())),
                child: const Text('Lupa password?'),
              ),
            ),

            if (_galat != null) ...[
              Text(_galat!, style: AppTextStyles.body.copyWith(fontSize: 13, color: Colors.red.shade700)),
              const SizedBox(height: 12),
            ],

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkgreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _masuk ? null : _login,
                child: _masuk
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Masuk'),
              ),
            ),
            const SizedBox(height: 16),

            const CatatanBackend(
              judul: 'Catatan',
              butir: [
                'Sesi belum disimpan: refresh halaman kembali ke login.',
                'Login baru mengarah ke tampilan admin. Owner sudah ada tetapi belum punya peran di backend, '
                    'investor dan penanggung jawab belum dibuat.',
              ],
            ),
          ],
        ),
      ),
    );
  }
}
