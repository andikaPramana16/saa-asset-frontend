/// Satu baris riwayat mutasi stok material (barang masuk atau pemakaian).
class RiwayatStok {
  final DateTime? tanggal;
  final String jenis; // "Barang Masuk" / "Pemakaian Lapangan"
  final String keterangan;
  final double jumlah;
  final bool masuk;

  const RiwayatStok({
    required this.tanggal,
    required this.jenis,
    required this.keterangan,
    required this.jumlah,
    required this.masuk,
  });
}

/// Satu catatan inspeksi alat.
class InspeksiAlat {
  final String kondisi; // nama status alat, mis. "dipakai"
  final String catatan;

  /// Tanggal inspeksi (kolom createAt). Null kalau backend belum mengirimnya.
  final DateTime? tanggal;

  const InspeksiAlat({required this.kondisi, required this.catatan, this.tanggal});
}

/// Satu barang di inventaris lahan: bisa Material (habis pakai) atau Aset (alat/mesin).
class ItemInventaris {
  final int id;
  final String nama;
  final String kategori;
  final String tipe; // "Material" / "Aset"
  final double stok;
  final String satuan;
  final List<RiwayatStok> riwayat;
  final List<InspeksiAlat> inspeksi;

  /// Nama lahan tempat barang berada. Hanya diisi untuk laporan lintas lahan
  /// (Laporan Pemeliharaan); di Inventaris Lahan tidak dipakai.
  final String lokasi;

  const ItemInventaris({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.tipe,
    required this.stok,
    required this.satuan,
    this.riwayat = const [],
    this.inspeksi = const [],
    this.lokasi = '-',
  });

  bool get isAset => tipe.toLowerCase() == 'aset';
  bool get isMaterial => !isAset;

  /// Status alat dari inspeksi terakhir (list inspeksi sudah diurutkan dari lama ke baru).
  String get statusSaatIni => inspeksi.isEmpty ? '-' : inspeksi.last.kondisi;

  /// Tanggal inspeksi terbaru, atau null kalau belum ada tanggalnya.
  DateTime? get updateTerakhir => inspeksi.isEmpty ? null : inspeksi.last.tanggal;

  String get stokTampil => formatAngka(stok);

  static DateTime? parseTanggal(Object? teks) =>
      DateTime.tryParse(((teks ?? '') as String).replaceFirst(' ', 'T'));

  /// 2026-11-13 -> "13-11-2026"; null -> "-"
  static String formatTanggal(DateTime? t) {
    if (t == null) return '-';
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(t.day)}-${dua(t.month)}-${t.year}';
  }

  /// 120.0 -> "120", 12.5 -> "12,5"
  static String formatAngka(double v) {
    final teks = v == v.truncate() ? v.truncate().toString() : v.toString();
    return teks.replaceAll('.', ',');
  }
}
