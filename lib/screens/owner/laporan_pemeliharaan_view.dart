import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/models/inventaris.dart';
import 'package:saa_asset_management_frontend/services/inventaris_service.dart';
import 'package:saa_asset_management_frontend/widgets/filter_laporan.dart';

class LaporanPemeliharaanView extends StatefulWidget {
  const LaporanPemeliharaanView({super.key});

  @override
  State<LaporanPemeliharaanView> createState() => _LaporanPemeliharaanViewState();
}

class _LaporanPemeliharaanViewState extends State<LaporanPemeliharaanView> {
  late Future<List<ItemInventaris>> _futureAset;

  String? _kondisi;
  String? _lahan;
  DateTimeRange? _tanggal;

  @override
  void initState() {
    super.initState();
    _futureAset = InventarisService.fetchAsetSemuaLahan();
  }

  void _muatUlang() {
    setState(() {
      _futureAset = InventarisService.fetchAsetSemuaLahan();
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
          Text('Laporan Pemeliharaan & Kondisi Aset', style: AppTextStyles.heading3Bold),
          const SizedBox(height: 24),

          Expanded(
            child: FutureBuilder<List<ItemInventaris>>(
              future: _futureAset,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Gagal memuat laporan pemeliharaan', style: AppTextStyles.bodyBold),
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
                    .where((a) =>
                        cocokPilihan(_kondisi, a.statusSaatIni) &&
                        cocokPilihan(_lahan, a.lokasi) &&
                        dalamRentang(a.updateTerakhir, _tanggal))
                    .toList();

                return Column(
                  children: [
                    BarisFilter(
                      filter: [
                        FilterDropdown(
                          label: 'Kondisi',
                          pilihan: pilihanUnik(semua.map((a) => a.statusSaatIni)),
                          nilai: _kondisi,
                          onChanged: (v) => setState(() => _kondisi = v),
                        ),
                        FilterDropdown(
                          label: 'Lahan',
                          pilihan: pilihanUnik(semua.map((a) => a.lokasi)),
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
                                semua.isEmpty ? 'Belum ada data aset' : 'Tidak ada data yang cocok dengan filter',
                                style: AppTextStyles.body,
                              ),
                            )
                          : ListView.builder(
                              itemCount: tampil.length,
                              itemBuilder: (context, index) {
                                return ExpandablePemeliharaanRow(
                                  aset: tampil[index],
                                  isLast: index == tampil.length - 1,
                                );
                              },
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

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text('Nama Barang', style: AppTextStyles.bodyBold.copyWith(fontSize: 13))),
          Expanded(flex: 2, child: Text('Lokasi', style: AppTextStyles.bodyBold.copyWith(fontSize: 13))),
          Expanded(flex: 2, child: Text('Kondisi Saat Ini', style: AppTextStyles.bodyBold.copyWith(fontSize: 13))),
          Expanded(flex: 2, child: Text('Update Terakhir', style: AppTextStyles.bodyBold.copyWith(fontSize: 13))),
          const SizedBox(width: 24),
        ],
      ),
    );
  }
}

class ExpandablePemeliharaanRow extends StatefulWidget {
  final ItemInventaris aset;
  final bool isLast;

  const ExpandablePemeliharaanRow({super.key, required this.aset, this.isLast = false});

  @override
  State<ExpandablePemeliharaanRow> createState() => _ExpandablePemeliharaanRowState();
}

class _ExpandablePemeliharaanRowState extends State<ExpandablePemeliharaanRow> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final aset = widget.aset;
    final List<InspeksiAlat> inspeksi = aset.inspeksi;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: widget.isLast ? const BorderRadius.vertical(bottom: Radius.circular(8)) : BorderRadius.zero,
        border: Border(
          left: BorderSide(color: Colors.grey.shade300),
          right: BorderSide(color: Colors.grey.shade300),
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Row(
                children: [
                  Expanded(flex: 2, child: Text(aset.nama, style: AppTextStyles.body.copyWith(fontSize: 14))),
                  Expanded(flex: 2, child: Text(aset.lokasi, style: AppTextStyles.body.copyWith(fontSize: 14))),
                  Expanded(flex: 2, child: Text(aset.statusSaatIni, style: AppTextStyles.body.copyWith(fontSize: 14))),
                  Expanded(flex: 2, child: Text(ItemInventaris.formatTanggal(aset.updateTerakhir), style: AppTextStyles.body.copyWith(fontSize: 14))),
                  Icon(_isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.grey.shade600),
                ],
              ),
            ),
          ),

          if (_isExpanded && inspeksi.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(left: 24, right: 24, bottom: 24, top: 8),
              padding: const EdgeInsets.only(left: 12, right: 12, top: 12),
              decoration: BoxDecoration(
                color: Colors.white, 
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300)
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(flex: 2, child: Text('Tanggal Inspeksi', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                      Expanded(flex: 2, child: Text('Kondisi', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                      Expanded(flex: 4, child: Text('Catatan Fisik', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Divider(height: 1, color: Colors.black12),
                  ),
                  
                  ...inspeksi.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Row(
                        children: [
                          Expanded(flex: 2, child: Text(ItemInventaris.formatTanggal(item.tanggal), style: AppTextStyles.body.copyWith(fontSize: 14))),
                          Expanded(flex: 2, child: Text(item.kondisi, style: AppTextStyles.body.copyWith(fontSize: 14))),
                          Expanded(flex: 4, child: Text(item.catatan, style: AppTextStyles.body.copyWith(fontSize: 14))),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            
          if (_isExpanded && inspeksi.isEmpty)
             const Padding(
               padding: EdgeInsets.only(bottom: 24.0),
               child: Text('Belum ada log inspeksi untuk aset ini.', style: TextStyle(color: Colors.grey)),
             )
        ],
      ),
    );
  }
}