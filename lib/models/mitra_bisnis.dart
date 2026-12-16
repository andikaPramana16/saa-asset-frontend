import 'package:saa_asset_management_frontend/models/lahan.dart';
import 'package:saa_asset_management_frontend/models/user.dart';

/// Satu baris investasi milik investor pada sebuah lahan (isi tabel yang dibuka).
class DetailInvestasi {
  final String namaLahan;
  final double nominal;

  /// Nama status dari /statusinvestasi.
  final String status;

  /// Nama dokumen kontrak (/dokumenkontrak), "-" kalau belum ada.
  final String dokumen;

  const DetailInvestasi({
    required this.namaLahan,
    required this.nominal,
    required this.status,
    required this.dokumen,
  });

  String get nominalTampil => 'Rp. ${Lahan.ribuan(nominal)}';
}

/// Satu mitra bisnis (user dengan role investor) beserta lahan dan investasinya.
class MitraBisnis {
  final User user;
  final int totalLahan;
  final List<DetailInvestasi> detail;

  const MitraBisnis({
    required this.user,
    required this.totalLahan,
    this.detail = const [],
  });

  String get nama => user.namaTampil.isEmpty ? '-' : user.namaTampil;

  double get totalInvestasi => detail.fold(0.0, (jumlah, d) => jumlah + d.nominal);

  String get totalInvestasiTampil => 'Rp. ${Lahan.ribuan(totalInvestasi)}';

  /// Status unik dari semua investasinya, mis. "status investasi 1, status investasi 2".
  String get statusKontrak {
    final unik = <String>[];
    for (final d in detail) {
      if (d.status != '-' && !unik.contains(d.status)) unik.add(d.status);
    }
    return unik.isEmpty ? '-' : unik.join(', ');
  }
}
