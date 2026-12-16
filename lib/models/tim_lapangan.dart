import 'package:saa_asset_management_frontend/models/user.dart';

/// Satu anggota tim lapangan (user dengan role "penanggung jawab")
/// beserta status dan lahan yang dikelolanya.
class TimLapangan {
  final User user;

  /// Nama status dari /statususer, misalnya "Aktif" atau "Non aktif".
  final String status;

  /// Nama lahan yang IdPenanggungJawab-nya sama dengan user ini.
  final List<String> lahanDikelola;

  /// Belum ada foto profil di backend (yang ada hanya fotoKTP), jadi pakai placeholder.
  final String gambar;

  const TimLapangan({
    required this.user,
    required this.status,
    required this.lahanDikelola,
    this.gambar = 'assets/images/pegawai_dummy.png',
  });

  String get nama => user.namaTampil.isEmpty ? '-' : user.namaTampil;
  int get totalLahan => lahanDikelola.length;
  bool get aktif => status.toLowerCase() == 'aktif';

  String get emailTampil => user.email.isEmpty ? '-' : user.email;
  String get kontakTampil => user.noKontak.isEmpty ? '-' : user.noKontak;
  String get nikTampil => user.nik.isEmpty ? '-' : user.nik;
}
