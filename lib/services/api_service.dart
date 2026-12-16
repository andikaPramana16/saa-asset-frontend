import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');


  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:1234';
    }
    return 'http://localhost:1234';
  }

  /// Kirim data JSON. Kalau server menolak, pesannya (field "message" dan "error")
  /// dilempar sebagai Exception supaya bisa ditampilkan ke pengguna.
  static Future<Map<String, dynamic>> postJson(String path, Map<String, dynamic> body) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl$path'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));

    Map<String, dynamic> hasil = {};
    try {
      hasil = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      // respons bukan JSON; pakai pesan bawaan di bawah
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final pesan = hasil['message'] ?? 'POST $path gagal (${response.statusCode})';
      final rinci = hasil['error'];
      throw Exception(rinci == null ? '$pesan' : '$pesan: $rinci');
    }
    return hasil;
  }

  static Future<List<Map<String, dynamic>>> getList(String path) async {
    final response = await http
        .get(Uri.parse('$baseUrl$path'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('GET $path gagal (${response.statusCode})');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'];
    if (data == null) return []; 

    return (data as List).cast<Map<String, dynamic>>();
  }
}
