import 'package:saa_asset_management_frontend/models/inventaris.dart';
import 'package:saa_asset_management_frontend/models/lahan.dart';
import 'package:saa_asset_management_frontend/models/progress_tracking.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';

class ProgressService {
  // Data pendukung bersifat opsional: kalau gagal, blok tetap tampil tanpa periode.
  static Future<List<Map<String, dynamic>>> _opsional(String path) =>
      ApiService.getList(path).catchError((_) => <Map<String, dynamic>>[]);

  /// Ambil id dari salah satu nama field (backend pernah mengganti "id" menjadi "idXxx").
  static int? _id(Map<String, dynamic> json, String a, String b) =>
      (json[a] ?? json[b]) as int?;

  /// Nama kategori aktivitas -> urutan tahap di garis progres (lihat PeriodeTanam.labelTahap).
  static int? _urutanTahap(String nama) {
    switch (nama.trim().toLowerCase()) {
      case 'persiapan':
        return 0;
      case 'menanam':
      case 'tanam':
        return 1;
      case 'perawatan':
        return 2;
      case 'panen':
        return 3;
    }
    return null;
  }

  /// Progres semua blok di satu lahan. Satu tab untuk tiap pasangan blok dan komoditas.
  ///
  /// Aktivitas masuk ke sebuah periode kalau komoditas lahannya sama dan tanggalnya
  /// berada di dalam rentang periode itu.
  static Future<List<BlokProgress>> fetchProgress(Lahan lahan) async {
    final r = await Future.wait([
      ApiService.getList('/bloklahan'),
      ApiService.getList('/komoditaslahan'),
      _opsional('/komoditas'),
      _opsional('/siklustanam'),
      _opsional('/activitylog'),
      _opsional('/kategoriaktivitas'),
    ]);

    final blokLahan = r[0].where((b) => b['idLahan'] == lahan.id).toList()
      ..sort((a, b) => (_id(a, 'idBlokLahan', 'id') ?? 0).compareTo(_id(b, 'idBlokLahan', 'id') ?? 0));

    final namaKomoditas = {
      for (final k in r[2])
        if (_id(k, 'id', 'idKomoditas') != null)
          _id(k, 'id', 'idKomoditas')!: ((k['namaKomoditas'] ?? '-') as String).trim(),
    };
    final tahapPerKategori = {
      for (final k in r[5])
        if (_id(k, 'id', 'idKategoriAktivitas') != null && _urutanTahap((k['namaKategoriAktivitas'] ?? '') as String) != null)
          _id(k, 'id', 'idKategoriAktivitas')!: _urutanTahap((k['namaKategoriAktivitas'] ?? '') as String)!,
    };

    final hasil = <BlokProgress>[];
    for (final b in blokLahan) {
      final idBlok = _id(b, 'idBlokLahan', 'id');
      final namaBlok = ((b['namaBlokLahan'] ?? '-') as String).trim();
      final komoditasDiBlok = r[1].where((k) => k['idBlokLahan'] == idBlok).toList();

      if (komoditasDiBlok.isEmpty) {
        hasil.add(BlokProgress(namaBlok: namaBlok, komoditas: '-'));
        continue;
      }

      for (final k in komoditasDiBlok) {
        final idKomoditasLahan = _id(k, 'id', 'idKomoditasLahan');
        hasil.add(BlokProgress(
          namaBlok: namaBlok,
          komoditas: namaKomoditas[k['idKomoditas']] ?? '-',
          periode: _periodeUntuk(idKomoditasLahan, r[3], r[4], tahapPerKategori),
        ));
      }
    }
    return hasil;
  }

  static List<PeriodeTanam> _periodeUntuk(
    int? idKomoditasLahan,
    List<Map<String, dynamic>> siklus,
    List<Map<String, dynamic>> aktivitas,
    Map<int, int> tahapPerKategori,
  ) {
    if (idKomoditasLahan == null) return const [];

    // aktivitas komoditas lahan ini yang kategorinya termasuk tahap di garis progres
    final kegiatan = <({DateTime waktu, int tahap})>[];
    for (final a in aktivitas) {
      if (a['idKomoditasLahan'] != idKomoditasLahan) continue;
      final tahap = tahapPerKategori[a['idKategoriAktivitas']];
      final waktu = ItemInventaris.parseTanggal(a['tanggalWaktu']);
      if (tahap == null || waktu == null) continue;
      kegiatan.add((waktu: waktu, tahap: tahap));
    }

    final hasil = <PeriodeTanam>[];
    for (final s in siklus) {
      if (s['idKomoditasLahan'] != idKomoditasLahan) continue;
      final mulai = ItemInventaris.parseTanggal(s['tanggalMulai']);
      final selesai = ItemInventaris.parseTanggal(s['tanggalSelesai']);

      final dalamPeriode = kegiatan.where((g) =>
          (mulai == null || !g.waktu.isBefore(mulai)) &&
          (selesai == null || !g.waktu.isAfter(selesai)));

      hasil.add(PeriodeTanam(
        idSiklus: _id(s, 'idSiklus', 'id') ?? 0,
        mulai: mulai,
        selesai: selesai,
        tahap: _statusTahap(dalamPeriode.toList()),
      ));
    }

    // yang sedang berjalan di atas, lalu yang paling baru dimulai
    hasil.sort((a, b) {
      if (a.berjalan != b.berjalan) return a.berjalan ? -1 : 1;
      if (a.mulai == null) return 1;
      if (b.mulai == null) return -1;
      return b.mulai!.compareTo(a.mulai!);
    });
    return hasil;
  }

  /// Tahap terakhir yang dikerjakan menjadi "aktif", tahap sebelumnya "selesai", sisanya
  /// "belum". Kalau tahap terakhirnya Panen, seluruh tahap dianggap selesai.
  static List<StatusTahap> _statusTahap(List<({DateTime waktu, int tahap})> kegiatan) {
    final jumlah = PeriodeTanam.labelTahap.length;
    if (kegiatan.isEmpty) return List.filled(jumlah, StatusTahap.belum);

    var terakhir = kegiatan.first;
    for (final g in kegiatan) {
      final lebihBaru = g.waktu.isAfter(terakhir.waktu) ||
          (g.waktu.isAtSameMomentAs(terakhir.waktu) && g.tahap > terakhir.tahap);
      if (lebihBaru) terakhir = g;
    }

    return List.generate(jumlah, (i) {
      if (i < terakhir.tahap) return StatusTahap.selesai;
      if (i == terakhir.tahap) {
        return i == jumlah - 1 ? StatusTahap.selesai : StatusTahap.aktif;
      }
      return StatusTahap.belum;
    });
  }
}
