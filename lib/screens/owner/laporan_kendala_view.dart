import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/models/insiden.dart';
import 'package:saa_asset_management_frontend/services/insiden_service.dart';
import 'package:saa_asset_management_frontend/widgets/filter_laporan.dart';

class LaporanKendalaView extends StatefulWidget {
  const LaporanKendalaView({super.key});

  @override
  State<LaporanKendalaView> createState() => _LaporanKendalaViewState();
}

class _LaporanKendalaViewState extends State<LaporanKendalaView> {
  static const _kolom = ['Tanggal Lapor', 'Nama Lahan', 'Kategori Kendala', 'Tingkat Urgensi', 'Status Penyelesaian', 'Deskripsi Kendala'];
  static const _flex = [2, 2, 2, 2, 2, 4];

  late Future<List<Insiden>> _futureInsiden;

  String? _kategori;
  String? _urgensi;
  String? _status;
  String? _lahan;
  DateTimeRange? _tanggal;

  @override
  void initState() {
    super.initState();
    _futureInsiden = InsidenService.fetchInsiden();
  }

  void _muatUlang() {
    setState(() {
      _futureInsiden = InsidenService.fetchInsiden();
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
          Text('Laporan Insiden / Kendala', style: AppTextStyles.heading3Bold),
          const SizedBox(height: 24),

          Expanded(
            child: FutureBuilder<List<Insiden>>(
              future: _futureInsiden,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Gagal memuat laporan kendala', style: AppTextStyles.bodyBold),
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
                        cocokPilihan(_urgensi, d.urgensi) &&
                        cocokPilihan(_status, d.status) &&
                        cocokPilihan(_lahan, d.namaLahan) &&
                        dalamRentang(d.tanggal, _tanggal))
                    .toList();

                return Column(
                  children: [
                    BarisFilter(
                      filter: [
                        FilterDropdown(
                          label: 'Kategori',
                          width: 140,
                          pilihan: pilihanUnik(semua.map((d) => d.kategori)),
                          nilai: _kategori,
                          onChanged: (v) => setState(() => _kategori = v),
                        ),
                        FilterDropdown(
                          label: 'Urgensi',
                          width: 140,
                          pilihan: pilihanUnik(semua.map((d) => d.urgensi)),
                          nilai: _urgensi,
                          onChanged: (v) => setState(() => _urgensi = v),
                        ),
                        FilterDropdown(
                          label: 'Status',
                          width: 160,
                          pilihan: pilihanUnik(semua.map((d) => d.status)),
                          nilai: _status,
                          onChanged: (v) => setState(() => _status = v),
                        ),
                        FilterDropdown(
                          label: 'Lahan',
                          width: 140,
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
                                semua.isEmpty ? 'Belum ada laporan kendala' : 'Tidak ada data yang cocok dengan filter',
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

  Widget _buildRow(Insiden data, bool isLast) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: _flex[0], child: Text(data.tanggalTampil, style: AppTextStyles.body.copyWith(fontSize: 14))),
          Expanded(flex: _flex[1], child: Text(data.namaLahan, style: AppTextStyles.body.copyWith(fontSize: 14))),
          Expanded(flex: _flex[2], child: Text(data.kategori, style: AppTextStyles.body.copyWith(fontSize: 14))),
          Expanded(flex: _flex[3], child: _buildUrgensiText(data.urgensi)),
          Expanded(flex: _flex[4], child: Text(data.status, style: AppTextStyles.body.copyWith(fontSize: 14))),
          Expanded(flex: _flex[5], child: Text(data.deskripsi, style: AppTextStyles.body.copyWith(fontSize: 14, color: Colors.grey.shade700))),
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

  Widget _buildUrgensiText(String urgensi) {
    Color textColor = Colors.grey.shade800;
    if (urgensi == 'Tinggi') {
      textColor = Colors.red.shade700;
    } else if (urgensi == 'Sedang') {
      textColor = Colors.orange.shade700;
    } else if (urgensi == 'Rendah') {
      textColor = Colors.green.shade700;
    }

    return Text(urgensi, style: AppTextStyles.body.copyWith(fontSize: 14, color: textColor));
  }
}
