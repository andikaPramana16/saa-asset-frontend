import 'package:saa_asset_management_frontend/models/inventaris.dart';
import 'package:saa_asset_management_frontend/models/user.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';

/// Satu investasi (pendanaan) di sebuah lahan.
class AlokasiPendanaan {
  final int idInvestasi;
  final String namaInvestor;
  final String namaLahan;
  final double nominal;
  final String status;
  final DateTime? tanggal;

  const AlokasiPendanaan({
    required this.idInvestasi,
    required this.namaInvestor,
    required this.namaLahan,
    required this.nominal,
    required this.status,
    required this.tanggal,
  });
}

/// Satu dokumen kontrak/MoU milik sebuah investasi.
class DokumenLegal {
  final String nomorKontrak;
  final String namaDokumen;
  final String namaInvestor;
  final String namaLahan;
  final DateTime? mulai;
  final DateTime? selesai;
  final String file;

  const DokumenLegal({
    required this.nomorKontrak,
    required this.namaDokumen,
    required this.namaInvestor,
    required this.namaLahan,
    required this.mulai,
    required this.selesai,
    required this.file,
  });

  String get periode => '${ItemInventaris.formatTanggal(mulai)} s/d ${ItemInventaris.formatTanggal(selesai)}';
}

class DataKemitraan {
  final List<AlokasiPendanaan> alokasi;
  final List<DokumenLegal> dokumen;

  /// Untuk dropdown di formulir: id -> nama.
  final Map<int, String> investor;
  final Map<int, String> lahan;

  const DataKemitraan({
    required this.alokasi,
    required this.dokumen,
    required this.investor,
    required this.lahan,
  });
}

class KemitraanService {
  static Future<List<Map<String, dynamic>>> _opsional(String path) =>
      ApiService.getList(path).catchError((_) => <Map<String, dynamic>>[]);

  /// /investasi memakai PascalCase, endpoint lain camelCase: dicoba dua-duanya.
  static Object? _f(Map<String, dynamic> json, String key) =>
      json[key] ?? json[key[0].toLowerCase() + key.substring(1)];

  static int? _int(Object? v) => v is num ? v.toInt() : null;

  static String _teks(Object? v) {
    final t = ((v ?? '') as String).trim();
    return t.isEmpty ? '-' : t;
  }

  static Future<DataKemitraan> fetch() async {
    final r = await Future.wait([
      ApiService.getList('/investasi'),
      ApiService.getList('/lahan'),
      _opsional('/investor'),
      _opsional('/statusinvestasi'),
      _opsional('/dokumenkontrak'),
    ]);

    // lahan.IdInvestor = idInvestor yang dikirim /investor
    final investor = {
      for (final u in r[2])
        if (_int(u['idInvestor']) != null) _int(u['idInvestor'])!: User.fromJson(u).namaTampil,
    };
    final lahan = {
      for (final l in r[1])
        if (_int(_f(l, 'IdLahan') ?? l['Id']) != null) _int(_f(l, 'IdLahan') ?? l['Id'])!: l,
    };
    final status = {
      for (final s in r[3])
        if (_int(_f(s, 'Id')) != null) _int(_f(s, 'Id'))!: _teks(s['namaStatusInvestasi']),
    };

    String namaInvestorLahan(Map<String, dynamic>? l) => investor[_int(l?['IdInvestor'])] ?? '-';

    final alokasi = <AlokasiPendanaan>[];
    final investasiPerId = <int, Map<String, dynamic>>{};
    for (final i in r[0]) {
      final id = _int(_f(i, 'Id'));
      if (id != null) investasiPerId[id] = i;
      final l = lahan[_int(_f(i, 'IdLahan'))];
      alokasi.add(AlokasiPendanaan(
        idInvestasi: id ?? 0,
        namaInvestor: namaInvestorLahan(l),
        namaLahan: _teks(l?['NamaLahan']),
        nominal: ((_f(i, 'Nominal') ?? 0) as num).toDouble(),
        status: status[_int(_f(i, 'IdStatusInvestasi'))] ?? '-',
        tanggal: ItemInventaris.parseTanggal(_f(i, 'TanggalInvestasi')),
      ));
    }
    alokasi.sort((a, b) {
      if (a.tanggal == null) return 1;
      if (b.tanggal == null) return -1;
      return b.tanggal!.compareTo(a.tanggal!);
    });

    final dokumen = <DokumenLegal>[];
    for (final d in r[4]) {
      final l = lahan[_int(_f(investasiPerId[_int(_f(d, 'IdInvest'))] ?? {}, 'IdLahan'))];
      dokumen.add(DokumenLegal(
        nomorKontrak: _teks(_f(d, 'NomorKontrak')),
        namaDokumen: _teks(d['namaDokumen']),
        namaInvestor: namaInvestorLahan(l),
        namaLahan: _teks(l?['NamaLahan']),
        mulai: ItemInventaris.parseTanggal(d['tanggalMulai']),
        selesai: ItemInventaris.parseTanggal(d['tanggalSelesai']),
        file: _teks(d['fileDokumen']),
      ));
    }

    return DataKemitraan(
      alokasi: alokasi,
      dokumen: dokumen,
      investor: investor,
      lahan: {for (final e in lahan.entries) e.key: _teks(e.value['NamaLahan'])},
    );
  }
}
