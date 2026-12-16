import 'dart:convert';

import 'package:saa_asset_management_frontend/models/user.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';

class HasilLogin {
  final String token;
  final User user;

  const HasilLogin({required this.token, required this.user});
}

class AuthService {
  /// Id peran di backend.
  static const peranAdmin = 1;
  static const peranInvestor = 2;
  static const peranPenanggungJawab = 3;

  /// Masuk lewat POST /auth/login. Backend hanya mengembalikan token, jadi id user diambil dari
  /// klaim "sub" di token, lalu peran dicari di /user.
  /// Melempar Exception dengan pesan dari server (mis. "Password salah").
  static Future<HasilLogin> login(String username, String password) async {
    final respons = await ApiService.postJson('/auth/login', {'username': username, 'password': password});

    final token = respons['token'];
    if (token is! String || token.isEmpty) throw Exception('Server tidak mengirim token');

    final idUser = idDariToken(token);
    if (idUser == null) throw Exception('Token dari server tidak dikenali');

    final users = await ApiService.getList('/user');
    final cocok = users.where((u) => u['idUser'] == idUser);
    if (cocok.isEmpty) throw Exception('Akun tidak ditemukan (mungkin sudah dihapus)');

    return HasilLogin(token: token, user: User.fromJson(cocok.first));
  }

  /// Id user dari klaim "sub" di JWT, atau null kalau bentuknya tidak valid.
  static int? idDariToken(String token) {
    try {
      final bagian = token.split('.');
      if (bagian.length != 3) return null;
      final isi = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(bagian[1])))) as Map<String, dynamic>;
      final sub = isi['sub'];
      return sub is num ? sub.toInt() : null;
    } catch (_) {
      return null;
    }
  }

  static String namaPeran(int idRole) => switch (idRole) {
        peranAdmin => 'admin',
        peranInvestor => 'investor',
        peranPenanggungJawab => 'penanggung jawab',
        _ => 'tidak dikenal',
      };
}
