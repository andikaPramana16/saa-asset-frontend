import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/models/aktivitas_lahan.dart';
import 'package:saa_asset_management_frontend/models/lahan.dart';
import 'package:saa_asset_management_frontend/services/aktivitas_service.dart';
import 'package:saa_asset_management_frontend/widgets/filter_laporan.dart';

class LogAktivitasView extends StatefulWidget {
  final Lahan lahan;

  const LogAktivitasView({super.key, required this.lahan});

  @override
  State<LogAktivitasView> createState() => _LogAktivitasViewState();
}

class _LogAktivitasViewState extends State<LogAktivitasView> {
  static const _kolom = ['Tanggal', 'Blok Lahan', 'Kategori Aktivitas', 'Penanggungjawab', 'Material Terpakai', 'Jumlah', 'Satuan', 'Deskripsi'];
  static const _flex = [2, 2, 2, 2, 2, 1, 1, 3];

  late Future<List<AktivitasLahan>> _futureLog;

  String? _kategori;
  String? _blok;
  DateTimeRange? _tanggal;

  @override
  void initState() {
    super.initState();
    _futureLog = AktivitasService.fetchLogAktivitas(widget.lahan);
  }

  void _muatUlang() {
    setState(() {
      _futureLog = AktivitasService.fetchLogAktivitas(widget.lahan);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.whiteGreen,
      padding: const EdgeInsets.only(left: 32, right: 32, bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Log Aktivitas Lapangan', style: AppTextStyles.heading3Bold),
          const SizedBox(height: 4),
          Text(widget.lahan.namaLahan, style: AppTextStyles.subHeading),
          const SizedBox(height: 24),

          Expanded(
            child: FutureBuilder<List<AktivitasLahan>>(
              future: _futureLog,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Gagal memuat log aktivitas', style: AppTextStyles.bodyBold),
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
                        cocokPilihan(_blok, d.namaBlok) &&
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
                          label: 'Blok Lahan',
                          pilihan: pilihanUnik(semua.map((d) => d.namaBlok)),
                          nilai: _blok,
                          onChanged: (v) => setState(() => _blok = v),
                        ),
                        FilterTanggal(nilai: _tanggal, onChanged: (v) => setState(() => _tanggal = v)),
                      ],
                    ),
                    const SizedBox(height: 24),

                    _buildTableHeader(),
                    Expanded(
                      child: tampil.isEmpty
                          ? Center(
                              child: Text(
                                semua.isEmpty ? 'Belum ada aktivitas di lahan ini' : 'Tidak ada data yang cocok dengan filter',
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

  Widget _buildRow(AktivitasLahan data, bool isLast) {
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
          Expanded(flex: _flex[0], child: Text(data.tanggalTampil, style: AppTextStyles.body.copyWith(fontSize: 14))),
          Expanded(
            flex: _flex[1],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.namaBlok, style: AppTextStyles.body.copyWith(fontSize: 14)),
                if (data.komoditas != '-')
                  Text(data.komoditas, style: AppTextStyles.body.copyWith(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ),
          Expanded(flex: _flex[2], child: Text(data.kategori, style: AppTextStyles.body.copyWith(fontSize: 14))),
          Expanded(flex: _flex[3], child: Text(data.pic, style: AppTextStyles.body.copyWith(fontSize: 14))),
          Expanded(flex: _flex[4], child: Text(data.material, style: AppTextStyles.body.copyWith(fontSize: 14))),
          Expanded(flex: _flex[5], child: Text(data.jumlahTampil, style: AppTextStyles.body.copyWith(fontSize: 14))),
          Expanded(flex: _flex[6], child: Text(data.satuan, style: AppTextStyles.body.copyWith(fontSize: 14))),
          Expanded(flex: _flex[7], child: Text(data.deskripsi, style: AppTextStyles.body.copyWith(fontSize: 14))),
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
