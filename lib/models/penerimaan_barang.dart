import 'package:saa_asset_management_frontend/models/inventaris.dart';

/// Satu catatan barang masuk (pengadaan) di Laporan Aliran Logistik.
class PenerimaanBarang {
  final DateTime? tanggal;
  final String material;
  final String kategori;
  final double kuantitas;
  final String satuan;
  final String namaLahan;
  final String vendor;

  /// Backend belum mencatat siapa yang menerima barang, jadi diisi dengan
  /// penanggung jawab lahan tempat barang itu berada.
  final String pic;

  const PenerimaanBarang({
    required this.tanggal,
    required this.material,
    required this.kategori,
    required this.kuantitas,
    required this.satuan,
    required this.namaLahan,
    required this.vendor,
    required this.pic,
  });

  String get tanggalTampil => ItemInventaris.formatTanggal(tanggal);

  String get kuantitasTampil => ItemInventaris.formatAngka(kuantitas);
}
