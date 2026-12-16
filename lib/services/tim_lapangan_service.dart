import 'package:saa_asset_management_frontend/models/tim_lapangan.dart';
import 'package:saa_asset_management_frontend/models/user.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';

class TimLapanganService {
  static Future<List<TimLapangan>> fetchTimLapangan() async {
    final results = await Future.wait([
      ApiService.getList('/penanggungjawab'),
      ApiService.getList('/statususer'),
      ApiService.getList('/lahan'),
    ]);

    final namaStatus = <int, String>{
      for (final s in results[1])
        s['id'] as int: _kapital((s['namaStatusUser'] ?? '') as String),
    };

    final lahanPerPj = <int, List<String>>{};
    for (final l in results[2]) {
      final idPj = l['IdPenanggungJawab'] as int?;
      if (idPj == null) continue;
      lahanPerPj.putIfAbsent(idPj, () => []).add((l['NamaLahan'] ?? '-') as String);
    }

    return results[0]
        .map(User.fromJson)
        .map((u) => TimLapangan(
              user: u,
              status: namaStatus[u.idStatusUser] ?? '-',
              lahanDikelola: lahanPerPj[u.idUser] ?? const [],
            ))
        .toList();
  }

  static String _kapital(String teks) =>
      teks.isEmpty ? teks : teks[0].toUpperCase() + teks.substring(1);
}
