import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/models/inventaris.dart';
import 'package:saa_asset_management_frontend/models/laporan_inventaris.dart';
import 'package:saa_asset_management_frontend/services/laporan_inventaris_service.dart';
import 'package:saa_asset_management_frontend/widgets/filter_laporan.dart';

class LaporanInventarisView extends StatefulWidget {
  const LaporanInventarisView({super.key});

  @override
  State<LaporanInventarisView> createState() => _LaporanInventarisViewState();
}

class _LaporanInventarisViewState extends State<LaporanInventarisView> {
  int _selectedTabIndex = 0;
  late Future<LaporanInventaris> _futureLaporan;

  String? _kategori;
  String? _lahan;
  DateTimeRange? _tanggal;

  @override
  void initState() {
    super.initState();
    _futureLaporan = LaporanInventarisService.fetchLaporan();
  }

  void _muatUlang() {
    setState(() {
      _futureLaporan = LaporanInventarisService.fetchLaporan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.whiteGreen,
      padding: const EdgeInsets.only(left: 32, right: 32, bottom: 32, top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Laporan Inventaris & Mutasi', style: AppTextStyles.heading3Bold),
          const SizedBox(height: 24),

          Expanded(
            child: FutureBuilder<LaporanInventaris>(
              future: _futureLaporan,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Gagal memuat laporan inventaris', style: AppTextStyles.bodyBold),
                        const SizedBox(height: 8),
                        Text('${snapshot.error}', style: AppTextStyles.body.copyWith(fontSize: 12)),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _muatUlang, child: const Text('Coba lagi')),
                      ],
                    ),
                  );
                }

                final semua = snapshot.data!;
                final adaFilter = _kategori != null || _lahan != null || (_selectedTabIndex != 0 && _tanggal != null);

                // Filter tanggal tidak berlaku di Saldo Stok karena tabel itu tidak punya tanggal.
                final tampil = LaporanInventaris(
                  saldo: semua.saldo
                      .where((d) => cocokPilihan(_kategori, d.kategori) && cocokPilihan(_lahan, d.namaLahan))
                      .toList(),
                  pemakaian: semua.pemakaian
                      .where((d) =>
                          cocokPilihan(_kategori, d.kategori) &&
                          cocokPilihan(_lahan, d.namaLahan) &&
                          dalamRentang(d.tanggal, _tanggal))
                      .toList(),
                  selisih: semua.selisih
                      .where((d) =>
                          cocokPilihan(_kategori, d.kategori) &&
                          cocokPilihan(_lahan, d.namaLahan) &&
                          dalamRentang(d.tanggal, _tanggal))
                      .toList(),
                );

                return Column(
                  children: [
                    BarisFilter(
                      filter: [
                        FilterDropdown(
                          label: 'Kategori',
                          pilihan: pilihanUnik([
                            ...semua.saldo.map((d) => d.kategori),
                            ...semua.pemakaian.map((d) => d.kategori),
                            ...semua.selisih.map((d) => d.kategori),
                          ]),
                          nilai: _kategori,
                          onChanged: (v) => setState(() => _kategori = v),
                        ),
                        FilterDropdown(
                          label: 'Lahan',
                          pilihan: pilihanUnik([
                            ...semua.saldo.map((d) => d.namaLahan),
                            ...semua.pemakaian.map((d) => d.namaLahan),
                            ...semua.selisih.map((d) => d.namaLahan),
                          ]),
                          nilai: _lahan,
                          onChanged: (v) => setState(() => _lahan = v),
                        ),
                        if (_selectedTabIndex != 0)
                          FilterTanggal(nilai: _tanggal, onChanged: (v) => setState(() => _tanggal = v)),
                      ],
                      aksi: const TombolExport(),
                    ),
                    const SizedBox(height: 24),

                    _buildTabGroup(),
                    const SizedBox(height: 24),

                    Expanded(child: _buildSelectedTable(tampil, adaFilter)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabGroup() {
    final List<String> tabs = ['Saldo Stok', 'Pemakaian Material', 'Selisih Stock Opname'];
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(tabs.length, (index) {
          final isActive = _selectedTabIndex == index;
          return InkWell(
            onTap: () => setState(() => _selectedTabIndex = index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? AppColors.darkgreen : Colors.transparent,
                borderRadius: BorderRadius.horizontal(
                  left: index == 0 ? const Radius.circular(7) : Radius.zero,
                  right: index == tabs.length - 1 ? const Radius.circular(7) : Radius.zero,
                ),
                border: index != tabs.length - 1 ? Border(right: BorderSide(color: Colors.grey.shade400)) : null,
              ),
              child: Text(
                tabs[index],
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey.shade600,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSelectedTable(LaporanInventaris laporan, bool adaFilter) {
    const angka = ItemInventaris.formatAngka;
    const tanggal = ItemInventaris.formatTanggal;
    const cocokFilter = 'Tidak ada data yang cocok dengan filter';

    if (_selectedTabIndex == 0) {
      return _buildTableLayout(
        headers: ['Nama Material', 'Kategori', 'Lahan', 'Stok Awal', 'Stok Masuk', 'Stok Keluar', 'Sisa Terakhir', 'Satuan'],
        rows: [
          for (final d in laporan.saldo)
            [d.material, d.kategori, d.namaLahan, angka(d.stokAwal), angka(d.masuk), angka(d.keluar), angka(d.sisa), d.satuan],
        ],
        pesanKosong: adaFilter ? cocokFilter : 'Belum ada material',
      );
    } else if (_selectedTabIndex == 1) {
      return _buildTableLayout(
        headers: ['Tanggal Pakai', 'Nama Material', 'Kategori', 'Jumlah Terpakai', 'Satuan', 'Lahan', 'Aktivitas Terkait', 'Penanggung Jawab'],
        rows: [
          for (final d in laporan.pemakaian)
            [tanggal(d.tanggal), d.material, d.kategori, angka(d.jumlah), d.satuan, d.namaLahan, d.aktivitas, d.pic],
        ],
        pesanKosong: adaFilter ? cocokFilter : 'Belum ada pemakaian material',
      );
    } else {
      return _buildTableLayout(
        headers: ['Tanggal Lapor', 'Nama Material', 'Kategori', 'Jumlah Selisih', 'Satuan', 'Lahan', 'Alasan', 'Pelapor'],
        rows: [
          for (final d in laporan.selisih)
            [
              tanggal(d.tanggal),
              d.material,
              d.kategori,
              d.selisih > 0 ? '+${angka(d.selisih)}' : angka(d.selisih),
              d.satuan,
              d.namaLahan,
              d.alasan,
              d.pelapor,
            ],
        ],
        pesanKosong: adaFilter ? cocokFilter : 'Belum ada data stock opname',
      );
    }
  }

  Widget _buildTableLayout({
    required List<String> headers,
    required List<List<String>> rows,
    required String pesanKosong,
  }) {
    return Column(
      children: [
        _buildTableHeader(headers),
        Expanded(
          child: rows.isEmpty
              ? Center(child: Text(pesanKosong, style: AppTextStyles.body))
              : ListView.builder(
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final isLast = index == rows.length - 1;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: isLast ? const BorderRadius.vertical(bottom: Radius.circular(8)) : BorderRadius.zero,
                        border: Border(
                          left: BorderSide(color: Colors.grey.shade300),
                          right: BorderSide(color: Colors.grey.shade300),
                          bottom: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      child: Row(
                        children: rows[index]
                            .map((text) => Expanded(flex: 2, child: Text(text, style: AppTextStyles.body.copyWith(fontSize: 14))))
                            .toList(),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildTableHeader(List<String> columns) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(
        children: columns.map((col) => Expanded(flex: 2, child: Text(col, style: AppTextStyles.bodyBold.copyWith(fontSize: 14)))).toList(),
      ),
    );
  }
}
