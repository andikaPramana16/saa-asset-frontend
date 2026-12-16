import 'package:saa_asset_management_frontend/models/inventaris.dart';

/// Satu baris Log Aktivitas Lapangan. Kalau satu aktivitas memakai beberapa material,
/// tiap material menjadi satu baris sendiri.
class AktivitasLahan {
  final DateTime? tanggal;
  final String namaBlok;
  final String komoditas;
  final String kategori;

  /// Backend belum mencatat pelaku aktivitas, jadi diisi dengan penanggung jawab lahan.
  final String pic;

  /// Nama material yang dipakai, "-" kalau aktivitas ini tidak memakai material.
  final String material;
  final double? jumlah;
  final String satuan;
  final String deskripsi;

  const AktivitasLahan({
    required this.tanggal,
    required this.namaBlok,
    required this.komoditas,
    required this.kategori,
    required this.pic,
    required this.material,
    required this.jumlah,
    required this.satuan,
    required this.deskripsi,
  });

  String get tanggalTampil => ItemInventaris.formatTanggal(tanggal);

  String get jumlahTampil => jumlah == null ? '-' : ItemInventaris.formatAngka(jumlah!);
}
