import 'package:saa_asset_management_frontend/models/informasi_investasi.dart';
import 'package:saa_asset_management_frontend/models/lahan.dart';
import 'package:saa_asset_management_frontend/models/user.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';

class InvestasiService {
  // Data pendukung bersifat opsional: kalau gagal, bagian itu tampil "-".
  static Future<List<Map<String, dynamic>>> _opsional(String path) =>
      ApiService.getList(path).catchError((_) => <Map<String, dynamic>>[]);

  /// Nama field di backend belum konsisten (/investasi memakai PascalCase, endpoint lain
  /// camelCase), jadi dicoba dua-duanya: "IdLahan" lalu "idLahan".
  static Object? _f(Map<String, dynamic> json, String key) =>
      json[key] ?? json[key[0].toLowerCase() + key.substring(1)];

  static int? _int(Object? v) => v is num ? v.toInt() : null;

  /// Rantainya:
  ///   lahan.IdInvestor = id /investordetail -> idUser -> /user (nama investor)
  ///   /investasi (IdLahan) -> /statusinvestasi, dan /dokumenkontrak (IdInvest = id investasi)
  static Future<InformasiInvestasi> fetchInformasi(Lahan lahan) async {
    final r = await Future.wait([
      ApiService.getList('/investasi'),
      _opsional('/investordetail'),
      _opsional('/user'),
      _opsional('/statusinvestasi'),
      _opsional('/dokumenkontrak'),
    ]);

    // nama investor
    var namaInvestor = '-';
    final detail = r[1].where((d) => _int(_f(d, 'Id') ?? d['idInvestor']) == lahan.idInvestor);
    if (detail.isNotEmpty) {
      final idUser = _int(detail.first['idUser']);
      for (final u in r[2].map(User.fromJson)) {
        if (u.idUser == idUser && u.namaTampil.isNotEmpty) namaInvestor = u.namaTampil;
      }
    }

    // investasi milik lahan ini
    final investasi = r[0].where((i) => _int(_f(i, 'IdLahan')) == lahan.id).toList();

    final namaStatus = {
      for (final s in r[3])
        if (_int(_f(s, 'Id')) != null)
          _int(_f(s, 'Id'))!: ((s['namaStatusInvestasi'] ?? '-') as String).trim(),
    };

    final status = <String>[];
    var total = 0.0;
    final idInvestasi = <int>{};
    for (final i in investasi) {
      total += ((_f(i, 'Nominal') ?? 0) as num).toDouble();
      final nama = namaStatus[_int(_f(i, 'IdStatusInvestasi'))];
      if (nama != null && !status.contains(nama)) status.add(nama);
      final id = _int(_f(i, 'Id'));
      if (id != null) idInvestasi.add(id);
    }

    final dokumen = <String>[];
    for (final d in r[4]) {
      final idInvest = _int(_f(d, 'IdInvest'));
      final nama = ((d['namaDokumen'] ?? '') as String).trim();
      if (idInvest != null && idInvestasi.contains(idInvest) && nama.isNotEmpty && !dokumen.contains(nama)) {
        dokumen.add(nama);
      }
    }

    return InformasiInvestasi(
      namaInvestor: namaInvestor,
      status: status.isEmpty ? '-' : status.join(', '),
      totalNominal: total,
      dokumen: dokumen.isEmpty ? '-' : dokumen.join(', '),
      adaInvestasi: investasi.isNotEmpty,
    );
  }
}
