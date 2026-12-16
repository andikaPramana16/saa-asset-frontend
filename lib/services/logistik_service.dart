import 'package:saa_asset_management_frontend/models/inventaris.dart';
import 'package:saa_asset_management_frontend/models/penerimaan_barang.dart';
import 'package:saa_asset_management_frontend/models/user.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';

class LogistikService {
  // Tabel pendukung bersifat opsional: kalau gagal, laporan tetap tampil dengan "-".
  static Future<List<Map<String, dynamic>>> _opsional(String path) =>
      ApiService.getList(path).catchError((_) => <Map<String, dynamic>>[]);

  /// id -> nama. Backend pernah mengganti "id" menjadi "idXxx" di beberapa endpoint,
  /// jadi dicoba keduanya.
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

  /// Semua barang masuk, yang terbaru di atas.
  static Future<List<PenerimaanBarang>> fetchPenerimaan() async {
    final r = await Future.wait([
      ApiService.getList('/penerimaanbarang'),
      ApiService.getList('/inventory'),
      _opsional('/kategoriinventory'),
      _opsional('/satuan'),
      _opsional('/lahan'),
      _opsional('/user'),
    ]);

    final barang = {
      for (final b in r[1])
        if ((b['id'] ?? b['idInventory']) != null) (b['id'] ?? b['idInventory']) as int: b,
    };
    final kategori = _petaNama(r[2], 'idKategori', 'namaKategori');
    final satuan = _petaNama(r[3], 'idSatuan', 'namaSatuan');
    final lahan = {
      for (final l in r[4])
        if ((l['IdLahan'] ?? l['Id']) != null) (l['IdLahan'] ?? l['Id']) as int: l,
    };
    final namaUser = {for (final u in r[5].map(User.fromJson)) u.idUser: u.namaTampil};

    final daftar = r[0].map((p) {
      final b = barang[p['idInventory']];
      final l = lahan[b?['idLahan']];
      final pj = namaUser[l?['IdPenanggungJawab']];

      return PenerimaanBarang(
        tanggal: ItemInventaris.parseTanggal(p['tanggalPenerimaan']),
        material: (b?['namaBarang'] ?? '-') as String,
        kategori: kategori[b?['idKategori']] ?? '-',
        kuantitas: ((p['kuantitas'] ?? 0) as num).toDouble(),
        satuan: satuan[b?['idSatuan']] ?? '-',
        namaLahan: (l?['NamaLahan'] ?? '-') as String,
        vendor: (p['namaTokoVendor'] ?? '-') as String,
        pic: (pj == null || pj.isEmpty) ? '-' : pj,
      );
    }).toList();

    // terbaru di atas; yang tanpa tanggal di paling bawah
    daftar.sort((a, b) {
      if (a.tanggal == null) return 1;
      if (b.tanggal == null) return -1;
      return b.tanggal!.compareTo(a.tanggal!);
    });
    return daftar;
  }
}
