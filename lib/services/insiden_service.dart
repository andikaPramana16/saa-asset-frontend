import 'package:saa_asset_management_frontend/models/insiden.dart';
import 'package:saa_asset_management_frontend/models/inventaris.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';

class InsidenService {
  // Tabel pendukung bersifat opsional: kalau gagal, laporan tetap tampil dengan "-".
  static Future<List<Map<String, dynamic>>> _opsional(String path) =>
      ApiService.getList(path).catchError((_) => <Map<String, dynamic>>[]);

  /// id -> nama. Backend pernah mengganti "id" menjadi "idXxx" di beberapa endpoint,
  /// jadi dicoba keduanya. Nama dipangkas agar spasi di ujung tidak ikut tampil.
  static Map<int, String> _petaNama(
    List<Map<String, dynamic>> data,
    String idField,
    String namaField,
  ) =>
      {
        for (final d in data)
          if ((d['id'] ?? d[idField]) != null)
            (d['id'] ?? d[idField]) as int: ((d[namaField] ?? '-') as String).trim(),
      };

  /// Semua insiden, yang terbaru di atas.
  static Future<List<Insiden>> fetchInsiden() async {
    final r = await Future.wait([
      ApiService.getList('/insiden'),
      _opsional('/lahan'),
      _opsional('/kategorikendala'),
      _opsional('/tingkaturgensi'),
      _opsional('/statuspenyelesaian'),
    ]);

    final namaLahan = {
      for (final l in r[1])
        if ((l['IdLahan'] ?? l['Id']) != null)
          (l['IdLahan'] ?? l['Id']) as int: (l['NamaLahan'] ?? '-') as String,
    };
    final kategori = _petaNama(r[2], 'idKategoriKendala', 'namaKategoriKendala');
    final urgensi = _petaNama(r[3], 'idTingkatUrgensi', 'namaTingkatUrgensi');
    final status = _petaNama(r[4], 'idStatusPenyelesaian', 'namaStatusPenyelesaian');

    final daftar = r[0]
        .map((i) => Insiden(
              tanggal: ItemInventaris.parseTanggal(i['tanggalLapor']),
              namaLahan: namaLahan[i['idLahan']] ?? '-',
              kategori: kategori[i['idKategoriKendala']] ?? '-',
              urgensi: urgensi[i['idTingkatUrgensi']] ?? '-',
              status: status[i['idStatusPenyelesaian']] ?? '-',
              deskripsi: (i['deskripsiKendala'] ?? '-') as String,
            ))
        .toList();

    // terbaru di atas; yang tanpa tanggal di paling bawah
    daftar.sort((a, b) {
      if (a.tanggal == null) return 1;
      if (b.tanggal == null) return -1;
      return b.tanggal!.compareTo(a.tanggal!);
    });
    return daftar;
  }
}
