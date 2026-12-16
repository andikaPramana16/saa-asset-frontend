import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/screens/admin/form_lahan_view.dart';
import 'package:saa_asset_management_frontend/services/admin_lahan_service.dart';
import 'package:saa_asset_management_frontend/widgets/admin_ui.dart';
import 'package:saa_asset_management_frontend/widgets/filter_laporan.dart';

class ManajemenLahanView extends StatefulWidget {
  const ManajemenLahanView({super.key});

  @override
  State<ManajemenLahanView> createState() => _ManajemenLahanViewState();
}

class _ManajemenLahanViewState extends State<ManajemenLahanView> {
  late Future<DataLahanAdmin> _futureLahan;

  final _cari = TextEditingController();
  String _kata = '';
  String? _penanggungJawab;
  String? _investor;
  String? _status;

  bool _formTerbuka = false;
  LahanAdmin? _ubah;

  @override
  void initState() {
    super.initState();
    _futureLahan = AdminLahanService.fetch();
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  void _muatUlang() {
    setState(() {
      _futureLahan = AdminLahanService.fetch();
    });
  }

  void _bukaForm({LahanAdmin? ubah}) => setState(() {
        _formTerbuka = true;
        _ubah = ubah;
      });

  void _tutupForm() => setState(() {
        _formTerbuka = false;
        _ubah = null;
      });

  bool _cocokKata(LahanAdmin d) {
    if (_kata.isEmpty) return true;
    return d.lahan.namaLahan.toLowerCase().contains(_kata) ||
        d.lahan.alamat.toLowerCase().contains(_kata) ||
        d.kota.toLowerCase().contains(_kata);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.whiteGreen,
      padding: const EdgeInsets.only(left: 32, right: 32, bottom: 32, top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _formTerbuka ? (_ubah == null ? 'Registrasi Lahan Baru' : 'Detail Lahan') : 'Manajemen Lahan',
            style: AppTextStyles.heading3Bold,
          ),
          const SizedBox(height: 24),

          Expanded(
            child: FutureBuilder<DataLahanAdmin>(
              future: _futureLahan,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Gagal memuat data lahan', style: AppTextStyles.bodyBold),
                        const SizedBox(height: 8),
                        Text('${snapshot.error}', style: AppTextStyles.body.copyWith(fontSize: 12)),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _muatUlang, child: const Text('Coba lagi')),
                      ],
                    ),
                  );
                }

                final data = snapshot.data!;
                if (_formTerbuka) {
                  return FormLahanView(pilihan: data.pilihan, ubah: _ubah, onKembali: _tutupForm);
                }

                final semua = data.lahan;
                final tampil = semua
                    .where((d) =>
                        _cocokKata(d) &&
                        cocokPilihan(_penanggungJawab, d.namaPenanggungJawab) &&
                        cocokPilihan(_investor, d.namaInvestor) &&
                        cocokPilihan(_status, d.namaStatus))
                    .toList();

                return Column(
                  children: [
                    BarisFilter(
                      filter: [
                        _buildKolomCari(),
                        FilterDropdown(
                          label: 'Penanggung Jawab',
                          width: 190,
                          pilihan: pilihanUnik(semua.map((d) => d.namaPenanggungJawab)),
                          nilai: _penanggungJawab,
                          onChanged: (v) => setState(() => _penanggungJawab = v),
                        ),
                        FilterDropdown(
                          label: 'Investor',
                          pilihan: pilihanUnik(semua.map((d) => d.namaInvestor)),
                          nilai: _investor,
                          onChanged: (v) => setState(() => _investor = v),
                        ),
                        FilterDropdown(
                          label: 'Status',
                          width: 140,
                          pilihan: pilihanUnik(semua.map((d) => d.namaStatus)),
                          nilai: _status,
                          onChanged: (v) => setState(() => _status = v),
                        ),
                      ],
                      aksi: TombolHijau(label: 'Registrasi Lahan Baru', ikon: Icons.add, onTap: () => _bukaForm()),
                    ),
                    const SizedBox(height: 24),

                    Expanded(
                      child: TabelData(
                        kolom: const ['Nama Lahan', 'Lokasi', 'Luas', 'Nilai Lahan', 'Penanggung Jawab', 'Investor', 'Status'],
                        flex: const [3, 2, 2, 3, 3, 3, 2],
                        baris: [
                          for (final d in tampil)
                            [
                              d.lahan.namaLahan,
                              d.kota,
                              d.lahan.luasLahanTampil,
                              d.lahan.nilaiLahanTampil,
                              d.namaPenanggungJawab,
                              d.namaInvestor,
                              d.namaStatus,
                            ],
                        ],
                        aksi: [
                          for (final d in tampil)
                            (context) => IconButton(
                                  tooltip: 'Lihat detail',
                                  icon: Icon(Icons.edit_outlined, color: Colors.grey.shade600, size: 20),
                                  onPressed: () => _bukaForm(ubah: d),
                                ),
                        ],
                        pesanKosong: semua.isEmpty ? 'Belum ada lahan' : 'Tidak ada data yang cocok dengan filter',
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

  Widget _buildKolomCari() {
    return SizedBox(
      width: 260,
      height: 40,
      child: TextField(
        controller: _cari,
        onChanged: (v) => setState(() => _kata = v.trim().toLowerCase()),
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Cari nama lahan, alamat, kota',
          hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          prefixIcon: Icon(Icons.search, size: 18, color: Colors.grey.shade600),
          suffixIcon: _kata.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded, size: 16),
                  onPressed: () {
                    _cari.clear();
                    setState(() => _kata = '');
                  },
                ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.darkgreen),
          ),
        ),
      ),
    );
  }
}
