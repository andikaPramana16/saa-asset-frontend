import 'package:saa_asset_management_frontend/models/inventaris.dart';

/// Satu laporan insiden / kendala di lahan.
class Insiden {
  final DateTime? tanggal;
  final String namaLahan;
  final String kategori;

  /// "Tinggi" / "Sedang" / "Rendah" (nama dari /tingkaturgensi).
  final String urgensi;

  /// "Belum Ditangani" / "Dalam Penanganan" / "Selesai" (nama dari /statuspenyelesaian).
  final String status;
  final String deskripsi;

  const Insiden({
    required this.tanggal,
    required this.namaLahan,
    required this.kategori,
    required this.urgensi,
    required this.status,
    required this.deskripsi,
  });

  /// 2026-12-14 -> "14-12-2026"; null -> "-"
  String get tanggalTampil => ItemInventaris.formatTanggal(tanggal);
}
