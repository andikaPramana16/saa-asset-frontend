import 'package:saa_asset_management_frontend/models/mitra_bisnis.dart';
import 'package:saa_asset_management_frontend/models/user.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';

class MitraBisnisService {
  static Future<List<Map<String, dynamic>>> _opsional(String path) =>
      ApiService.getList(path).catchError((_) => <Map<String, dynamic>>[]);

  static Object? _f(Map<String, dynamic> json, String key) =>
      json[key] ?? json[key[0].toLowerCase() + key.substring(1)];

  static int? _int(Object? v) => v is num ? v.toInt() : null;

  /// Semua nama status dari /statusinvestasi, termasuk yang belum dipakai investasi mana pun.
  /// Kalau gagal diambil, daftarnya kosong (tombol filter lalu memakai status yang ada di data).
  static Future<List<String>> fetchDaftarStatus() async {
    final data = await _opsional('/statusinvestasi');
    return [
      for (final s in data)
        if (((s['namaStatusInvestasi'] ?? '') as String).trim().isNotEmpty)
          (s['namaStatusInvestasi'] as String).trim(),
    ];
  }

  static Future<List<MitraBisnis>> fetchMitraBisnis() async {
    final r = await Future.wait([
      ApiService.getList('/investor'),
      ApiService.getList('/lahan'),
      ApiService.getList('/investasi'),
      _opsional('/investordetail'),
      _opsional('/statusinvestasi'),
      _opsional('/dokumenkontrak'),
    ]);

    final idDetail = {
      for (final d in r[3])
        if (_int(d['idUser']) != null) _int(d['idUser'])!: _int(_f(d, 'Id')),
    };

    final statusInvestasi = {
      for (final s in r[4])
        if (_int(_f(s, 'Id')) != null)
          // di server ada nama dengan spasi di belakang ("Berjalan "), jadi dirapikan
          _int(_f(s, 'Id'))!: ((s['namaStatusInvestasi'] ?? '-') as String).trim(),
    };

    final dokumenPerInvestasi = <int, List<String>>{};
    for (final d in r[5]) {
      final idInvest = _int(_f(d, 'IdInvest'));
      final nama = (d['namaDokumen'] ?? '') as String;
      if (idInvest == null || nama.isEmpty) continue;
      dokumenPerInvestasi.putIfAbsent(idInvest, () => []).add(nama);
    }

    final investasiPerLahan = <int, List<Map<String, dynamic>>>{};
    for (final i in r[2]) {
      final idLahan = _int(_f(i, 'IdLahan'));
      if (idLahan == null) continue;
      investasiPerLahan.putIfAbsent(idLahan, () => []).add(i);
    }

    return r[0].map(User.fromJson).map((u) {
      final kunci = idDetail[u.idUser];
      final lahanMilik = kunci == null
          ? <Map<String, dynamic>>[]
          : r[1].where((l) => _int(l['IdInvestor']) == kunci).toList();

      final detail = <DetailInvestasi>[];
      for (final l in lahanMilik) {
        final idLahan = _int(l['IdLahan'] ?? l['Id']);
        for (final i in investasiPerLahan[idLahan] ?? const <Map<String, dynamic>>[]) {
          final dokumen = dokumenPerInvestasi[_int(_f(i, 'Id'))];
          detail.add(DetailInvestasi(
            namaLahan: (l['NamaLahan'] ?? '-') as String,
            nominal: ((_f(i, 'Nominal') ?? 0) as num).toDouble(),
            status: statusInvestasi[_int(_f(i, 'IdStatusInvestasi'))] ?? '-',
            dokumen: dokumen == null ? '-' : dokumen.join(', '),
          ));
        }
      }

      return MitraBisnis(user: u, totalLahan: lahanMilik.length, detail: detail);
    }).toList();
  }
}
