import 'package:saa_asset_management_frontend/models/inventaris.dart';
import 'package:saa_asset_management_frontend/models/laporan_inventaris.dart';
import 'package:saa_asset_management_frontend/models/user.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';

class LaporanInventarisService {
  // Tabel pendukung bersifat opsional: kalau gagal, laporan tetap tampil dengan "-".
  static Future<List<Map<String, dynamic>>> _opsional(String path) =>
      ApiService.getList(path).catchError((_) => <Map<String, dynamic>>[]);

  /// Ambil id dari salah satu nama field (backend pernah mengganti "id" menjadi "idXxx").
  static int? _id(Map<String, dynamic> json, String a, String b) =>
      (json[a] ?? json[b]) as int?;

  /// id -> baris datanya.
  static Map<int, Map<String, dynamic>> _peta(
    List<Map<String, dynamic>> data,
    String idField,
  ) =>
      {
        for (final d in data)
          if (_id(d, 'id', idField) != null) _id(d, 'id', idField)!: d,
      };

  static double _angka(Object? v) => ((v ?? 0) as num).toDouble();

  /// Buang sisa pembulatan seperti 0.30000000000000004.
  static double _bulatkan(double v) => double.parse(v.toStringAsFixed(2));

  static String _teks(Object? v) {
    final teks = ((v ?? '') as String).trim();
    return teks.isEmpty ? '-' : teks;
  }

  static int _terbaruDulu(DateTime? a, DateTime? b) {
    if (a == null) return b == null ? 0 : 1;
    if (b == null) return -1;
    return b.compareTo(a);
  }

  static Future<LaporanInventaris> fetchLaporan() async {
    // Lima pertama wajib: kalau salah satunya gagal, angka stoknya akan salah.
    final r = await Future.wait([
      ApiService.getList('/inventory'),
      ApiService.getList('/kategoriinventory'),
      ApiService.getList('/penerimaanbarang'),
      ApiService.getList('/pemakaianmaterial'),
      ApiService.getList('/opnamematerial'),
      _opsional('/satuan'),
      _opsional('/lahan'),
      _opsional('/user'),
      _opsional('/activitylog'),
      _opsional('/alasanpenyesuaian'),
    ]);

    final barang = _peta(r[0], 'idInventory');
    final kategori = _peta(r[1], 'idKategori');
    final satuan = _peta(r[5], 'idSatuan');
    final aktivitas = _peta(r[8], 'idActivity');
    final alasan = _peta(r[9], 'idAlasanPenyesuaian');
    final lahan = {
      for (final l in r[6])
        if (_id(l, 'IdLahan', 'Id') != null) _id(l, 'IdLahan', 'Id')!: l,
    };
    final namaUser = {for (final u in r[7].map(User.fromJson)) u.idUser: u.namaTampil};

    // Keterangan barang yang dipakai oleh ketiga tab.
    ({String material, String kategori, String satuan, String namaLahan, String pj}) info(Object? idBarang) {
      final b = barang[idBarang];
      final l = lahan[b?['idLahan']];
      return (
        material: _teks(b?['namaBarang']),
        kategori: _teks(kategori[b?['idKategori']]?['namaKategori']),
        satuan: _teks(satuan[b?['idSatuan']]?['namaSatuan']),
        namaLahan: _teks(l?['NamaLahan']),
        // penanggung jawab lahan, dipakai sebagai PIC dan pelapor
        pj: _teks(namaUser[l?['IdPenanggungJawab']]),
      );
    }

    final masuk = <Object?, double>{};
    for (final p in r[2]) {
      masuk[p['idInventory']] = (masuk[p['idInventory']] ?? 0) + _angka(p['kuantitas']);
    }
    final keluar = <Object?, double>{};
    for (final p in r[3]) {
      keluar[p['idInventory']] = (keluar[p['idInventory']] ?? 0) + _angka(p['jumlahTerpakai']);
    }
    final koreksi = <Object?, double>{};
    for (final o in r[4]) {
      koreksi[o['idInventory']] =
          (koreksi[o['idInventory']] ?? 0) + _angka(o['stokFisik']) - _angka(o['stokSistem']);
    }

    // Saldo stok hanya untuk material; alat/mesin ada di Laporan Pemeliharaan.
    final saldo = <SaldoStok>[];
    for (final e in barang.entries) {
      final tipe = ((kategori[e.value['idKategori']]?['tipe'] ?? 'Material') as String);
      if (tipe.toLowerCase() == 'aset') continue;

      final i = info(e.key);
      final sisa = _angka(e.value['stokSistem']);
      final m = masuk[e.key] ?? 0;
      final k = keluar[e.key] ?? 0;

      saldo.add(SaldoStok(
        material: i.material,
        kategori: i.kategori,
        namaLahan: i.namaLahan,
        // Backend tidak menyimpan stok awal, jadi dihitung mundur dari stok sekarang.
        // Selisih opname ikut dikurangkan karena simpan opname mengubah stok inventory.
        stokAwal: _bulatkan(sisa - m + k - (koreksi[e.key] ?? 0)),
        masuk: _bulatkan(m),
        keluar: _bulatkan(k),
        sisa: sisa,
        satuan: i.satuan,
      ));
    }

    final pemakaian = [
      for (final p in r[3])
        () {
          final i = info(p['idInventory']);
          final a = aktivitas[p['idActivity']];
          return PemakaianStok(
            tanggal: ItemInventaris.parseTanggal(a?['tanggalWaktu']),
            material: i.material,
            kategori: i.kategori,
            jumlah: _angka(p['jumlahTerpakai']),
            satuan: i.satuan,
            namaLahan: i.namaLahan,
            aktivitas: _teks(a?['deskripsiSingkat']),
            pic: i.pj,
          );
        }(),
    ]..sort((a, b) => _terbaruDulu(a.tanggal, b.tanggal));

    final selisih = [
      for (final o in r[4])
        () {
          final i = info(o['idInventory']);
          return SelisihOpname(
            tanggal: ItemInventaris.parseTanggal(o['createAt']),
            material: i.material,
            kategori: i.kategori,
            selisih: _bulatkan(_angka(o['stokFisik']) - _angka(o['stokSistem'])),
            satuan: i.satuan,
            namaLahan: i.namaLahan,
            alasan: _teks(alasan[o['idAlasanPenyesuaian']]?['namaAlasanPenyesuaian']),
            pelapor: i.pj,
          );
        }(),
    ]..sort((a, b) => _terbaruDulu(a.tanggal, b.tanggal));

    return LaporanInventaris(saldo: saldo, pemakaian: pemakaian, selisih: selisih);
  }
}
