import 'package:saa_asset_management_frontend/models/inventaris.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';

class InventarisService {
  
  static Future<List<Map<String, dynamic>>> _opsional(String path) =>
      ApiService.getList(path).catchError((_) => <Map<String, dynamic>>[]);

  
  static Object? _ambilTanggal(Map<String, dynamic> json) =>
      json['createAt'] ?? json['CreateAt'] ?? json['tanggal'] ?? json['Tanggal'];

  /// Barang milik satu lahan (halaman Inventaris Lahan).
  static Future<List<ItemInventaris>> fetchInventaris(int idLahan) =>
      _ambil(idLahan: idLahan);

  /// Semua aset (alat/mesin) dari seluruh lahan, lengkap dengan nama lahannya
  /// (Laporan Pemeliharaan).
  static Future<List<ItemInventaris>> fetchAsetSemuaLahan() async {
    final semua = await _ambil();
    return semua.where((i) => i.isAset).toList();
  }

  /// [idLahan] null berarti semua lahan.
  static Future<List<ItemInventaris>> _ambil({int? idLahan}) async {
    final r = await Future.wait([
      ApiService.getList('/inventory'),
      ApiService.getList('/kategoriinventory'),
      _opsional('/satuan'),
      _opsional('/penerimaanbarang'),
      _opsional('/pemakaianmaterial'),
      _opsional('/activitylog'),
      _opsional('/inspeksialat'),
      _opsional('/statusalat'),
      // nama lahan hanya perlu diambil untuk laporan lintas lahan
      idLahan == null ? _opsional('/lahan') : Future.value(<Map<String, dynamic>>[]),
    ]);

    final namaLahan = {
      for (final l in r[8])
        if ((l['IdLahan'] ?? l['Id']) != null)
          (l['IdLahan'] ?? l['Id']) as int: (l['NamaLahan'] ?? '-') as String,
    };

    final kategori = {for (final k in r[1]) k['id'] as int: k};
    // Backend sempat mengganti nama field "id" menjadi "idSatuan", terima keduanya
    final satuan = {
      for (final s in r[2])
        if ((s['idSatuan'] ?? s['id']) != null)
          (s['idSatuan'] ?? s['id']) as int: (s['namaSatuan'] ?? '') as String,
    };
    final aktivitas = {
      for (final a in r[5])
        if ((a['idActivity'] ?? a['id']) != null) (a['idActivity'] ?? a['id']) as int: a,
    };
    final statusAlat = {for (final s in r[7]) s['id'] as int: (s['namaStatusAlat'] ?? '-') as String};

    final barang = r[0].where((b) => idLahan == null || b['idLahan'] == idLahan);

    return barang.map((b) {
      final id = b['id'] as int;
      final namaSatuan = satuan[b['idSatuan']] ?? '';
      final kat = kategori[b['idKategori']];

      final riwayat = <RiwayatStok>[
        for (final p in r[3].where((p) => p['idInventory'] == id))
          RiwayatStok(
            tanggal: ItemInventaris.parseTanggal(p['tanggalPenerimaan']),
            jenis: 'Barang Masuk',
            keterangan: (p['namaTokoVendor'] ?? '-') as String,
            jumlah: ((p['kuantitas'] ?? 0) as num).toDouble(),
            masuk: true,
          ),
        for (final p in r[4].where((p) => p['idInventory'] == id))
          RiwayatStok(
            tanggal: ItemInventaris.parseTanggal(aktivitas[p['idActivity']]?['tanggalWaktu']),
            jenis: 'Pemakaian Lapangan',
            keterangan: (aktivitas[p['idActivity']]?['deskripsiSingkat'] ?? '-') as String,
            jumlah: ((p['jumlahTerpakai'] ?? 0) as num).toDouble(),
            masuk: false,
          ),
      ]..sort((a, b) {
          if (a.tanggal == null) return 1;
          if (b.tanggal == null) return -1;
          return b.tanggal!.compareTo(a.tanggal!); 
        });

      final inspeksi = [
        for (final i in r[6].where((i) => i['idInventory'] == id))
          InspeksiAlat(
            kondisi: statusAlat[i['idStatusAlat']] ?? '-',
            catatan: (i['catatan'] ?? '-') as String,
            tanggal: ItemInventaris.parseTanggal(_ambilTanggal(i)),
          ),
      ];
      
      if (inspeksi.every((x) => x.tanggal != null)) {
        inspeksi.sort((a, b) => a.tanggal!.compareTo(b.tanggal!));
      }

      return ItemInventaris(
        id: id,
        nama: (b['namaBarang'] ?? '-') as String,
        kategori: (kat?['namaKategori'] ?? '-') as String,
        tipe: (kat?['tipe'] ?? 'Material') as String,
        stok: ((b['stokSistem'] ?? 0) as num).toDouble(),
        satuan: namaSatuan,
        riwayat: riwayat,
        inspeksi: inspeksi,
        lokasi: namaLahan[b['idLahan']] ?? '-',
      );
    }).toList();
  }
}
