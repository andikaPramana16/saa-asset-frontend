/// Keadaan satu tahap pada garis progres.
enum StatusTahap { selesai, aktif, belum }

/// Satu periode tanam (baris di /siklustanam) beserta keadaan tiap tahapnya.
class PeriodeTanam {
  /// Urutan tahap pada garis progres; indeks list [tahap] mengikuti urutan ini.
  static const labelTahap = ['Persiapan', 'Tanam', 'Perawatan', 'Panen'];

  static const _bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

  final int idSiklus;
  final DateTime? mulai;

  /// Null berarti periode masih berjalan.
  final DateTime? selesai;
  final List<StatusTahap> tahap;

  const PeriodeTanam({
    required this.idSiklus,
    required this.mulai,
    required this.selesai,
    required this.tahap,
  });

  bool get berjalan => selesai == null;

  /// "14 Jun 2026 - 14 Nov 2026" atau "12 Okt 2026 - Sekarang (Aktif)"
  String get label {
    final akhir = selesai == null ? 'Sekarang (Aktif)' : _tanggal(selesai);
    return '${_tanggal(mulai)} - $akhir';
  }

  static String _tanggal(DateTime? t) => t == null ? '-' : '${t.day} ${_bulan[t.month - 1]} ${t.year}';
}

/// Satu tab di Progress Tracking: sebuah blok beserta komoditasnya dan periode tanamnya.
class BlokProgress {
  final String namaBlok;
  final String komoditas;

  /// Periode yang sedang berjalan di urutan pertama, lalu dari yang terbaru.
  final List<PeriodeTanam> periode;

  const BlokProgress({
    required this.namaBlok,
    required this.komoditas,
    this.periode = const [],
  });
}
