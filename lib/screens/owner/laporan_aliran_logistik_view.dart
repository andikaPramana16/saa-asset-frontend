import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/models/penerimaan_barang.dart';
import 'package:saa_asset_management_frontend/services/logistik_service.dart';
import 'package:saa_asset_management_frontend/widgets/filter_laporan.dart';

class LaporanAliranLogistikView extends StatefulWidget {
  const LaporanAliranLogistikView({super.key});

  @override
  State<LaporanAliranLogistikView> createState() => _LaporanAliranLogistikViewState();
}

class _LaporanAliranLogistikViewState extends State<LaporanAliranLogistikView> {
  static const _kolom = ['Tanggal Belanja', 'Nama Material', 'Kategori', 'Kuantitas Masuk', 'Satuan', 'Lahan', 'Vendor Toko', 'Pembeli / PJ'];
  static const _flex = [2, 2, 2, 2, 1, 2, 2, 2];

  late Future<List<PenerimaanBarang>> _futurePenerimaan;

  String? _kategori;
  String? _lahan;
  DateTimeRange? _tanggal;

  @override
  void initState() {
    super.initState();
    _futurePenerimaan = LogistikService.fetchPenerimaan();
  }

  void _muatUlang() {
    setState(() {
      _futurePenerimaan = LogistikService.fetchPenerimaan();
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
          Text('Laporan Pengadaan & Aliran Logistik', style: AppTextStyles.heading3Bold),
          const SizedBox(height: 24),

          Expanded(
            child: FutureBuilder<List<PenerimaanBarang>>(
              future: _futurePenerimaan,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Gagal memuat laporan logistik', style: AppTextStyles.bodyBold),
                        const SizedBox(height: 8),
                        Text('${snapshot.error}', style: AppTextStyles.body.copyWith(fontSize: 12)),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _muatUlang, child: const Text('Coba lagi')),
                      ],
                    ),
                  );
                }

                final semua = snapshot.data ?? [];
                final tampil = semua
                    .where((d) =>
                        cocokPilihan(_kategori, d.kategori) &&
                        cocokPilihan(_lahan, d.namaLahan) &&
                        dalamRentang(d.tanggal, _tanggal))
                    .toList();

                return Column(
                  children: [
                    BarisFilter(
                      filter: [
                        FilterDropdown(
                          label: 'Kategori',
                          pilihan: pilihanUnik(semua.map((d) => d.kategori)),
                          nilai: _kategori,
                          onChanged: (v) => setState(() => _kategori = v),
                        ),
                        FilterDropdown(
                          label: 'Lahan',
                          pilihan: pilihanUnik(semua.map((d) => d.namaLahan)),
                          nilai: _lahan,
                          onChanged: (v) => setState(() => _lahan = v),
                        ),
                        FilterTanggal(nilai: _tanggal, onChanged: (v) => setState(() => _tanggal = v)),
                      ],
                      aksi: const TombolExport(),
                    ),
                    const SizedBox(height: 24),

                    _buildTableHeader(),
                    Expanded(
                      child: tampil.isEmpty
                          ? Center(
                              child: Text(
                                semua.isEmpty ? 'Belum ada data barang masuk' : 'Tidak ada data yang cocok dengan filter',
                                style: AppTextStyles.body,
                              ),
                            )
                          : ListView.builder(
                              itemCount: tampil.length,
                              itemBuilder: (context, index) => _buildRow(tampil[index], index == tampil.length - 1),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(PenerimaanBarang data, bool isLast) {
    final isi = [data.tanggalTampil, data.material, data.kategori, data.kuantitasTampil, data.satuan, data.namaLahan, data.vendor, data.pic];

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
        children: [
          for (var i = 0; i < isi.length; i++)
            Expanded(flex: _flex[i], child: Text(isi[i], style: AppTextStyles.body.copyWith(fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _kolom.length; i++)
            Expanded(flex: _flex[i], child: Text(_kolom[i], style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
        ],
      ),
    );
  }
}
