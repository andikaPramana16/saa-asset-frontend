import 'package:saa_asset_management_frontend/models/lahan.dart';
import 'package:saa_asset_management_frontend/models/user.dart';
import 'package:saa_asset_management_frontend/services/api_service.dart';
import 'package:saa_asset_management_frontend/widgets/admin_ui.dart';

/// Satu baris tabel Manajemen Lahan.
class LahanAdmin {
  final Lahan lahan;
  final String kota;
  final String namaPenanggungJawab;
  final String namaInvestor;
  final String namaStatus;

  const LahanAdmin({
    required this.lahan,
    required this.kota,
    required this.namaPenanggungJawab,
    required this.namaInvestor,
    required this.namaStatus,
  });
}

/// Pilihan dropdown di formulir registrasi lahan (id -> nama).
class PilihanFormLahan {
  final Map<int, String> penanggungJawab;
  final Map<int, String> aksesListrik;
  final Map<int, String> sumberAir;
  final Map<int, String> aksesJalan;
  final Map<int, String> kualitasSinyal;

  const PilihanFormLahan({
    required this.penanggungJawab,
    required this.aksesListrik,
    required this.sumberAir,
    required this.aksesJalan,
    required this.kualitasSinyal,
  });
}

class DataLahanAdmin {
  final List<LahanAdmin> lahan;
  final PilihanFormLahan pilihan;

  const DataLahanAdmin({required this.lahan, required this.pilihan});
}

class AdminLahanService {
  static Future<List<Map<String, dynamic>>> _opsional(String path) =>
      ApiService.getList(path).catchError((_) => <Map<String, dynamic>>[]);

  static Map<int, String> _petaNama(List<Map<String, dynamic>> data, String idField, String namaField) => {
        for (final d in data)
          if ((d['id'] ?? d[idField]) != null) (d['id'] ?? d[idField]) as int: ((d[namaField] ?? '-') as String).trim(),
      };

  static Future<DataLahanAdmin> fetch() async {
    final r = await Future.wait([
      ApiService.getList('/lahan'),
      _opsional('/penanggungjawab'),
      _opsional('/investor'),
      _opsional('/statuslahan'),
      _opsional('/statususer'),
      _opsional('/akseslistrik'),
      _opsional('/sumberair'),
      _opsional('/aksesjalan'),
      _opsional('/kualitassinyal'),
    ]);

    final pj = {for (final u in r[1].map(User.fromJson)) u.idUser: u};
    final namaInvestor = {
      for (final u in r[2])
        if (u['idInvestor'] != null)
          u['idInvestor'] as int: User.fromJson(u).namaTampil,
    };
    final statusLahan = _petaNama(r[3], 'idStatusLahan', 'namaStatusLahan');
    final statusUser = _petaNama(r[4], 'idStatusUser', 'namaStatusUser');

    final lahan = r[0].map((json) {
      final l = Lahan.fromJson(json, namaPenanggungJawab: pj[json['IdPenanggungJawab']]?.namaTampil);
      return LahanAdmin(
        lahan: l,
        kota: ((json['Kota'] ?? '-') as String).trim(),
        namaPenanggungJawab: l.namaPenanggungJawab ?? '-',
        namaInvestor: namaInvestor[l.idInvestor] ?? '-',
        namaStatus: judulKata(statusLahan[json['IdStatusLahan']] ?? '-'),
      );
    }).toList();

    // hanya pengguna aktif yang boleh dipilih sebagai penanggung jawab
    final idAktif = statusUser.entries
        .where((e) => e.value.toLowerCase() == 'aktif')
        .map((e) => e.key)
        .toSet();
    final pjAktif = {
      for (final e in pj.entries)
        if (idAktif.isEmpty || idAktif.contains(e.value.idStatusUser)) e.key: e.value.namaTampil,
    };

    return DataLahanAdmin(
      lahan: lahan,
      pilihan: PilihanFormLahan(
        penanggungJawab: pjAktif,
        aksesListrik: _petaNama(r[5], 'idAksesListrik', 'namaAksesListrik'),
        sumberAir: _petaNama(r[6], 'idSumberAir', 'namaSumberAir'),
        aksesJalan: _petaNama(r[7], 'idAksesJalan', 'namaAksesJalan'),
        kualitasSinyal: _petaNama(r[8], 'idKualitasSinyal', 'namaKualitasSinyal'),
      ),
    );
  }
}
