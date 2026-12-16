import 'package:saa_asset_management_frontend/models/user.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';

/// Satu baris di tabel Manajemen Pengguna.
class PenggunaAdmin {
  final User user;
  final String namaPeran;
  final String namaStatus;

  const PenggunaAdmin({required this.user, required this.namaPeran, required this.namaStatus});

  /// Akun yang statusnya mengandung "non" (mis. "non aktif") dianggap tidak aktif.
  bool get aktif => !namaStatus.toLowerCase().contains('non');
}

/// Isi halaman: daftar pengguna beserta pilihan peran dan status untuk filter dan formulir.
class DataPengguna {
  final List<PenggunaAdmin> pengguna;
  final Map<int, String> peran;
  final Map<int, String> status;

  const DataPengguna({required this.pengguna, required this.peran, required this.status});
}

class PenggunaService {
  static Future<List<Map<String, dynamic>>> _opsional(String path) =>
      ApiService.getList(path).catchError((_) => <Map<String, dynamic>>[]);

  /// "penanggung jawab" -> "Penanggung Jawab"; "non aktif" -> "Non Aktif"
  static String _judul(String teks) => teks
      .trim()
      .split(RegExp(r'\s+'))
      .where((k) => k.isNotEmpty)
      .map((k) => k[0].toUpperCase() + k.substring(1))
      .join(' ');

  static Map<int, String> _petaNama(List<Map<String, dynamic>> data, String idField, String namaField) => {
        for (final d in data)
          if ((d['id'] ?? d[idField]) != null) (d['id'] ?? d[idField]) as int: _judul((d[namaField] ?? '-') as String),
      };

  static Future<DataPengguna> fetchPengguna() async {
    final r = await Future.wait([
      ApiService.getList('/user'),
      _opsional('/role'),
      _opsional('/statususer'),
    ]);

    final peran = _petaNama(r[1], 'idRole', 'namaRole');
    final status = _petaNama(r[2], 'idStatusUser', 'namaStatusUser');

    final pengguna = r[0].map(User.fromJson).map((u) {
      return PenggunaAdmin(
        user: u,
        namaPeran: peran[u.idRole] ?? '-',
        namaStatus: status[u.idStatusUser] ?? '-',
      );
    }).toList();

    return DataPengguna(pengguna: pengguna, peran: peran, status: status);
  }

  /// Buat akun baru lewat /auth/register. Backend hanya menyimpan peran, username, email,
  /// dan password (minimal 8 karakter); status otomatis aktif.
  static Future<void> register({
    required int idRole,
    required String username,
    required String email,
    required String password,
  }) async {
    await ApiService.postJson('/auth/register', {
      'IdRole': idRole,
      'username': username,
      'email': email,
      'password': password,
    });
  }
}
