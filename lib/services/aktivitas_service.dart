import 'package:saa_asset_management_frontend/models/aktivitas_lahan.dart';
import 'package:saa_asset_management_frontend/models/inventaris.dart';
import 'package:saa_asset_management_frontend/models/lahan.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';

class AktivitasService {
  // Tabel pendukung bersifat opsional: kalau gagal, log tetap tampil dengan "-".
  static Future<List<Map<String, dynamic>>> _opsional(String path) =>
      ApiService.getList(path).catchError((_) => <Map<String, dynamic>>[]);

  /// Ambil id dari salah satu nama field (backend pernah mengganti "id" menjadi "idXxx").
  static int? _id(Map<String, dynamic> json, String a, String b) =>
      (json[a] ?? json[b]) as int?;

  /// id -> nama.
  static Map<int, String> _petaNama(
    List<Map<String, dynamic>> data,
    String idField,
    String namaField,
  ) =>
      {
        for (final d in data)
          if (_id(d, 'id', idField) != null)
            _id(d, 'id', idField)!: ((d[namaField] ?? '-') as String).trim(),
      };

  /// Log aktivitas untuk satu lahan, yang terbaru di atas.
  ///
  /// Rantainya: aktivitas -> komoditas lahan -> blok lahan -> lahan. Material dari
  /// /pemakaianmaterial (lewat idActivity) lalu /inventory dan /satuan.
  static Future<List<AktivitasLahan>> fetchLogAktivitas(Lahan lahan) async {
    final r = await Future.wait([
      ApiService.getList('/activitylog'),
      ApiService.getList('/komoditaslahan'),
      ApiService.getList('/bloklahan'),
      _opsional('/kategoriaktivitas'),
      _opsional('/komoditas'),
      _opsional('/pemakaianmaterial'),
      _opsional('/inventory'),
      _opsional('/satuan'),
    ]);

    // blok milik lahan ini saja
    final blok = {
      for (final b in r[2])
        if (b['idLahan'] == lahan.id && _id(b, 'idBlokLahan', 'id') != null)
          _id(b, 'idBlokLahan', 'id')!: ((b['namaBlokLahan'] ?? '-') as String).trim(),
    };
    final komoditasNama = _petaNama(r[4], 'idKomoditas', 'namaKomoditas');
    final kategori = _petaNama(r[3], 'idKategoriAktivitas', 'namaKategoriAktivitas');
    final satuan = _petaNama(r[7], 'idSatuan', 'namaSatuan');

    // id komoditas lahan -> (nama blok, nama komoditas), hanya yang berada di lahan ini
    final komoditasLahan = <int, ({String blok, String komoditas})>{};
    for (final k in r[1]) {
      final id = _id(k, 'id', 'idKomoditasLahan');
      final namaBlok = blok[k['idBlokLahan']];
      if (id == null || namaBlok == null) continue;
      komoditasLahan[id] = (blok: namaBlok, komoditas: komoditasNama[k['idKomoditas']] ?? '-');
    }

    final barang = {
      for (final b in r[6])
        if (_id(b, 'id', 'idInventory') != null) _id(b, 'id', 'idInventory')!: b,
    };

    final pemakaianPerAktivitas = <int, List<Map<String, dynamic>>>{};
    for (final p in r[5]) {
      final idAktivitas = p['idActivity'] as int?;
      if (idAktivitas == null) continue;
      pemakaianPerAktivitas.putIfAbsent(idAktivitas, () => []).add(p);
    }

    final pic = (lahan.namaPenanggungJawab == null || lahan.namaPenanggungJawab!.isEmpty)
        ? '-'
        : lahan.namaPenanggungJawab!;

    final hasil = <AktivitasLahan>[];
    for (final a in r[0]) {
      final idAktivitas = _id(a, 'idActivity', 'id');
      final tempat = komoditasLahan[a['idKomoditasLahan']];
      if (idAktivitas == null || tempat == null) continue; // bukan aktivitas lahan ini

      AktivitasLahan baris({String material = '-', double? jumlah, String satuanTeks = '-'}) =>
          AktivitasLahan(
            tanggal: ItemInventaris.parseTanggal(a['tanggalWaktu']),
            namaBlok: tempat.blok,
            komoditas: tempat.komoditas,
            kategori: kategori[a['idKategoriAktivitas']] ?? '-',
            pic: pic,
            material: material,
            jumlah: jumlah,
            satuan: satuanTeks,
            deskripsi: (a['deskripsiSingkat'] ?? '-') as String,
          );

      final pemakaian = pemakaianPerAktivitas[idAktivitas] ?? const [];
      if (pemakaian.isEmpty) {
        hasil.add(baris());
        continue;
      }
      for (final p in pemakaian) {
        final b = barang[p['idInventory']];
        hasil.add(baris(
          material: (b?['namaBarang'] ?? '-') as String,
          jumlah: ((p['jumlahTerpakai'] ?? 0) as num).toDouble(),
          satuanTeks: satuan[b?['idSatuan']] ?? '-',
        ));
      }
    }

    // terbaru di atas; yang tanpa tanggal di paling bawah
    hasil.sort((a, b) {
      if (a.tanggal == null) return 1;
      if (b.tanggal == null) return -1;
      return b.tanggal!.compareTo(a.tanggal!);
    });
    return hasil;
  }
}
