import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/models/inventaris.dart';
import 'package:saa_asset_management_frontend/models/lahan.dart';
import 'package:saa_asset_management_frontend/screens/admin/form_kemitraan_dialog.dart';
import 'package:saa_asset_management_frontend/services/kemitraan_service.dart';
import 'package:saa_asset_management_frontend/widgets/admin_ui.dart';
import 'package:saa_asset_management_frontend/widgets/filter_laporan.dart';

class ManajemenKemitraanView extends StatefulWidget {
  const ManajemenKemitraanView({super.key});

  @override
  State<ManajemenKemitraanView> createState() => _ManajemenKemitraanViewState();
}

class _ManajemenKemitraanViewState extends State<ManajemenKemitraanView> {
  late Future<DataKemitraan> _futureData;

  int _tab = 0;
  String? _investor;
  String? _lahan;

  @override
  void initState() {
    super.initState();
    _futureData = KemitraanService.fetch();
  }

  void _muatUlang() {
    setState(() {
      _futureData = KemitraanService.fetch();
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
          Text('Manajemen Kemitraan', style: AppTextStyles.heading3Bold),
          const SizedBox(height: 24),

          Expanded(
            child: FutureBuilder<DataKemitraan>(
              future: _futureData,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Gagal memuat data kemitraan', style: AppTextStyles.bodyBold),
                        const SizedBox(height: 8),
                        Text('${snapshot.error}', style: AppTextStyles.body.copyWith(fontSize: 12)),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _muatUlang, child: const Text('Coba lagi')),
                      ],
                    ),
                  );
                }

                final data = snapshot.data!;
                final alokasi = data.alokasi
                    .where((a) => cocokPilihan(_investor, a.namaInvestor) && cocokPilihan(_lahan, a.namaLahan))
                    .toList();
                final dokumen = data.dokumen
                    .where((d) => cocokPilihan(_investor, d.namaInvestor) && cocokPilihan(_lahan, d.namaLahan))
                    .toList();

                final namaInvestor = pilihanUnik([
                  ...data.alokasi.map((a) => a.namaInvestor),
                  ...data.dokumen.map((d) => d.namaInvestor),
                ]);
                final namaLahan = pilihanUnik([
                  ...data.alokasi.map((a) => a.namaLahan),
                  ...data.dokumen.map((d) => d.namaLahan),
                ]);

                return Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TabPilihan(
                        judul: const ['Alokasi Pendanaan', 'Dokumen Legal'],
                        terpilih: _tab,
                        onChanged: (i) => setState(() => _tab = i),
                      ),
                    ),
                    const SizedBox(height: 16),

                    BarisFilter(
                      filter: [
                        FilterDropdown(
                          label: 'Investor',
                          pilihan: namaInvestor,
                          nilai: _investor,
                          onChanged: (v) => setState(() => _investor = v),
                        ),
                        FilterDropdown(
                          label: 'Lahan',
                          pilihan: namaLahan,
                          nilai: _lahan,
                          onChanged: (v) => setState(() => _lahan = v),
                        ),
                      ],
                      aksi: TombolHijau(
                        label: _tab == 0 ? 'Tambah Alokasi' : 'Unggah Dokumen',
                        ikon: Icons.add,
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (_) => _tab == 0
                              ? FormAlokasiDialog(investor: data.investor, lahan: data.lahan)
                              : FormDokumenDialog(alokasi: data.alokasi),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Expanded(child: _tab == 0 ? _buildAlokasi(data, alokasi) : _buildDokumen(data, dokumen)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlokasi(DataKemitraan data, List<AlokasiPendanaan> tampil) {
    return TabelData(
      kolom: const ['Investor', 'Lahan', 'Nominal Investasi', 'Status', 'Tanggal'],
      flex: const [3, 3, 3, 2, 2],
      baris: [
        for (final a in tampil)
          [a.namaInvestor, a.namaLahan, 'Rp. ${Lahan.ribuan(a.nominal)}', a.status, ItemInventaris.formatTanggal(a.tanggal)],
      ],
      pesanKosong: data.alokasi.isEmpty ? 'Belum ada alokasi pendanaan' : 'Tidak ada data yang cocok dengan filter',
    );
  }

  Widget _buildDokumen(DataKemitraan data, List<DokumenLegal> tampil) {
    return TabelData(
      kolom: const ['Nomor Kontrak', 'Nama Dokumen', 'Investor', 'Lahan', 'Periode', 'File'],
      flex: const [2, 2, 3, 3, 4, 3],
      baris: [
        for (final d in tampil) [d.nomorKontrak, d.namaDokumen, d.namaInvestor, d.namaLahan, d.periode, d.file],
      ],
      pesanKosong: data.dokumen.isEmpty ? 'Belum ada dokumen kontrak' : 'Tidak ada data yang cocok dengan filter',
    );
  }
}
