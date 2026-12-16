import 'package:saa_asset_management_frontend/models/lahan.dart';

/// Isi modal "Informasi Investasi" untuk satu lahan.
class InformasiInvestasi {
  /// Nama investor pemilik lahan, "-" kalau belum terhubung ke data investor.
  final String namaInvestor;

  /// Nama status dari /statusinvestasi. Kalau ada beberapa investasi dengan status
  /// berbeda, semuanya disebut.
  final String status;

  /// Jumlah seluruh investasi yang masuk ke lahan ini.
  final double totalNominal;

  /// Nama dokumen kontrak, "-" kalau belum ada.
  final String dokumen;

  /// False kalau belum ada satu pun investasi di lahan ini.
  final bool adaInvestasi;

  const InformasiInvestasi({
    required this.namaInvestor,
    required this.status,
    required this.totalNominal,
    required this.dokumen,
    required this.adaInvestasi,
  });

  String get nominalTampil => adaInvestasi ? 'Rp. ${Lahan.ribuan(totalNominal)}' : '-';
}
