/// Satu baris tab "Saldo Stok".
class SaldoStok {
  final String material;
  final String kategori;
  final String namaLahan;
  final double stokAwal;
  final double masuk;
  final double keluar;
  final double sisa;
  final String satuan;

  const SaldoStok({
    required this.material,
    required this.kategori,
    required this.namaLahan,
    required this.stokAwal,
    required this.masuk,
    required this.keluar,
    required this.sisa,
    required this.satuan,
  });
}

/// Satu baris tab "Pemakaian Material".
class PemakaianStok {
  final DateTime? tanggal;
  final String material;
  final String kategori;
  final double jumlah;
  final String satuan;
  final String namaLahan;
  final String aktivitas;
  final String pic;

  const PemakaianStok({
    required this.tanggal,
    required this.material,
    required this.kategori,
    required this.jumlah,
    required this.satuan,
    required this.namaLahan,
    required this.aktivitas,
    required this.pic,
  });
}

/// Satu baris tab "Selisih Stock Opname".
class SelisihOpname {
  final DateTime? tanggal;
  final String material;
  final String kategori;

  /// Stok fisik dikurangi stok sistem: minus berarti barangnya kurang.
  final double selisih;
  final String satuan;
  final String namaLahan;
  final String alasan;
  final String pelapor;

  const SelisihOpname({
    required this.tanggal,
    required this.material,
    required this.kategori,
    required this.selisih,
    required this.satuan,
    required this.namaLahan,
    required this.alasan,
    required this.pelapor,
  });
}

/// Isi ketiga tab Laporan Inventaris.
class LaporanInventaris {
  final List<SaldoStok> saldo;
  final List<PemakaianStok> pemakaian;
  final List<SelisihOpname> selisih;

  const LaporanInventaris({
    required this.saldo,
    required this.pemakaian,
    required this.selisih,
  });
}
