import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/services/pengguna_service.dart';

/// Formulir tambah pengguna. Kalau [ubah] diisi, tampil sebagai detail (hanya baca) karena
/// backend belum bisa menyimpan perubahan. Menutup dengan `true` kalau ada data yang berubah.
class FormPenggunaDialog extends StatefulWidget {
  final DataPengguna data;
  final PenggunaAdmin? ubah;

  const FormPenggunaDialog({super.key, required this.data, this.ubah});

  @override
  State<FormPenggunaDialog> createState() => _FormPenggunaDialogState();
}

class _FormPenggunaDialogState extends State<FormPenggunaDialog> {
  final _kunci = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _email;
  late final TextEditingController _username;
  final _password = TextEditingController();

  int? _idRole;
  bool _sembunyikanPassword = true;
  bool _menyimpan = false;
  String? _galat;

  bool get _modeUbah => widget.ubah != null;

  @override
  void initState() {
    super.initState();
    final u = widget.ubah?.user;
    _nama = TextEditingController(text: u?.namaUser ?? '');
    _email = TextEditingController(text: u?.email ?? '');
    _username = TextEditingController(text: u?.username ?? '');
    _idRole = u?.idRole;
  }

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_kunci.currentState!.validate()) return;

    setState(() {
      _menyimpan = true;
      _galat = null;
    });

    try {
      await PenggunaService.register(
        idRole: _idRole!,
        username: _username.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;

      final catatan = _nama.text.trim().isNotEmpty ? ' Nama lengkap belum tersimpan (menunggu backend).' : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pengguna "${_username.text.trim()}" berhasil dibuat.$catatan')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _galat = '$e'.replaceFirst('Exception: ', '');
      });
    }
  }

  InputDecoration _dekor(String label, {String? bantuan, Widget? akhiran}) => InputDecoration(
        labelText: label,
        helperText: bantuan,
        helperMaxLines: 2,
        suffixIcon: akhiran,
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.darkgreen, width: 2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final adaStatus = widget.data.status.entries.where((e) => e.value.toLowerCase().contains('aktif') && !e.value.toLowerCase().contains('non'));
    final idAktif = adaStatus.isEmpty ? null : adaStatus.first.key;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Form(
            key: _kunci,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _modeUbah ? 'Detail Pengguna' : 'Tambah Pengguna Baru',
                        style: AppTextStyles.heading3Bold.copyWith(fontSize: 18),
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Icon(Icons.close_rounded, color: Colors.grey.shade600, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (_modeUbah) ...[
                  _buildCatatan(
                    'Perubahan belum bisa disimpan: backend belum menerima perubahan email, username, '
                    'peran, dan status, dan PUT /user/:id masih mewajibkan unggah foto.',
                  ),
                  const SizedBox(height: 16),
                ],

                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.whiteGreen,
                      child: Icon(Icons.person_outline, color: AppColors.darkgreen, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Unggah foto profil belum tersedia (menunggu backend).',
                        style: AppTextStyles.body.copyWith(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                TextFormField(
                  controller: _nama,
                  readOnly: _modeUbah,
                  decoration: _dekor('Nama lengkap'),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _email,
                  readOnly: _modeUbah,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _dekor('Email'),
                  validator: (v) {
                    final teks = (v ?? '').trim();
                    if (teks.isEmpty) return 'Email wajib diisi';
                    if (!teks.contains('@')) return 'Format email tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _username,
                  readOnly: _modeUbah,
                  decoration: _dekor('Username'),
                  validator: (v) => (v ?? '').trim().isEmpty ? 'Username wajib diisi' : null,
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<int>(
                  initialValue: _idRole,
                  decoration: _dekor('Peran'),
                  items: [
                    for (final e in widget.data.peran.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: _modeUbah ? null : (v) => setState(() => _idRole = v),
                  validator: (v) => v == null ? 'Peran wajib dipilih' : null,
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<int>(
                  initialValue: _modeUbah ? widget.ubah!.user.idStatusUser : idAktif,
                  decoration: _dekor(
                    'Status akun',
                    bantuan: _modeUbah ? null : 'Akun baru otomatis aktif.',
                  ),
                  items: [
                    for (final e in widget.data.status.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: null,
                ),

                if (!_modeUbah) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _password,
                    obscureText: _sembunyikanPassword,
                    decoration: _dekor(
                      'Password sementara',
                      bantuan: 'Minimal 8 karakter.',
                      akhiran: IconButton(
                        icon: Icon(_sembunyikanPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                        onPressed: () => setState(() => _sembunyikanPassword = !_sembunyikanPassword),
                      ),
                    ),
                    validator: (v) => (v ?? '').length < 8 ? 'Password minimal 8 karakter' : null,
                  ),
                ],

                if (_galat != null) ...[
                  const SizedBox(height: 16),
                  Text(_galat!, style: AppTextStyles.body.copyWith(fontSize: 13, color: Colors.red.shade700)),
                ],
                const SizedBox(height: 24),

                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_modeUbah)
                      const Tooltip(
                        message: 'Menunggu endpoint status di backend',
                        child: OutlinedButton(onPressed: null, child: Text('Nonaktifkan Pengguna')),
                      ),
                    TextButton(
                      onPressed: _menyimpan ? null : () => Navigator.pop(context),
                      child: Text(_modeUbah ? 'Tutup' : 'Batal'),
                    ),
                    if (!_modeUbah)
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkgreen,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _menyimpan ? null : _simpan,
                        child: _menyimpan
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Simpan'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCatatan(String teks) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        border: Border.all(color: Colors.orange.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: Colors.orange.shade800),
          const SizedBox(width: 8),
          Expanded(child: Text(teks, style: AppTextStyles.body.copyWith(fontSize: 12, color: Colors.orange.shade900))),
        ],
      ),
    );
  }
}
