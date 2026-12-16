import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/screens/admin/form_pengguna_dialog.dart';
import 'package:saa_asset_management_frontend/services/pengguna_service.dart';
import 'package:saa_asset_management_frontend/widgets/filter_laporan.dart';

class ManajemenPenggunaView extends StatefulWidget {
  const ManajemenPenggunaView({super.key});

  @override
  State<ManajemenPenggunaView> createState() => _ManajemenPenggunaViewState();
}

class _ManajemenPenggunaViewState extends State<ManajemenPenggunaView> {
  static const _kolom = ['Nama', 'Username', 'Email', 'Peran', 'Status'];
  static const _flex = [3, 2, 3, 2, 2];

  late Future<DataPengguna> _futurePengguna;

  final _cari = TextEditingController();
  String _kata = '';
  String? _peran;
  String? _status;

  @override
  void initState() {
    super.initState();
    _futurePengguna = PenggunaService.fetchPengguna();
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  void _muatUlang() {
    setState(() {
      _futurePengguna = PenggunaService.fetchPengguna();
    });
  }

  Future<void> _bukaForm(DataPengguna data, {PenggunaAdmin? ubah}) async {
    final berubah = await showDialog<bool>(
      context: context,
      builder: (_) => FormPenggunaDialog(data: data, ubah: ubah),
    );
    if (berubah == true) _muatUlang();
  }

  bool _cocokKata(PenggunaAdmin p) {
    if (_kata.isEmpty) return true;
    final u = p.user;
    return u.namaUser.toLowerCase().contains(_kata) ||
        u.username.toLowerCase().contains(_kata) ||
        u.email.toLowerCase().contains(_kata);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.whiteGreen,
      padding: const EdgeInsets.only(left: 32, right: 32, bottom: 32, top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Manajemen Pengguna', style: AppTextStyles.heading3Bold),
          const SizedBox(height: 24),

          Expanded(
            child: FutureBuilder<DataPengguna>(
              future: _futurePengguna,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Gagal memuat data pengguna', style: AppTextStyles.bodyBold),
                        const SizedBox(height: 8),
                        Text('${snapshot.error}', style: AppTextStyles.body.copyWith(fontSize: 12)),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _muatUlang, child: const Text('Coba lagi')),
                      ],
                    ),
                  );
                }

                final data = snapshot.data!;
                final semua = data.pengguna;
                final tampil = semua
                    .where((p) =>
                        _cocokKata(p) &&
                        cocokPilihan(_peran, p.namaPeran) &&
                        cocokPilihan(_status, p.namaStatus))
                    .toList();

                return Column(
                  children: [
                    BarisFilter(
                      filter: [
                        _buildKolomCari(),
                        FilterDropdown(
                          label: 'Peran',
                          pilihan: pilihanUnik(data.peran.values),
                          nilai: _peran,
                          onChanged: (v) => setState(() => _peran = v),
                        ),
                        FilterDropdown(
                          label: 'Status',
                          pilihan: pilihanUnik(data.status.values),
                          nilai: _status,
                          onChanged: (v) => setState(() => _status = v),
                        ),
                      ],
                      aksi: _buildTombolTambah(data),
                    ),
                    const SizedBox(height: 24),

                    _buildTableHeader(),
                    Expanded(
                      child: tampil.isEmpty
                          ? Center(
                              child: Text(
                                semua.isEmpty ? 'Belum ada pengguna' : 'Tidak ada data yang cocok dengan filter',
                                style: AppTextStyles.body,
                              ),
                            )
                          : ListView.builder(
                              itemCount: tampil.length,
                              itemBuilder: (context, index) =>
                                  _buildRow(data, tampil[index], index == tampil.length - 1),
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
          hintText: 'Cari nama, username, email',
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

  Widget _buildTombolTambah(DataPengguna data) {
    return InkWell(
      onTap: () => _bukaForm(data),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(color: AppColors.darkgreen, borderRadius: BorderRadius.circular(8)),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Tambah Pengguna', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(DataPengguna data, PenggunaAdmin p, bool isLast) {
    final u = p.user;
    final isi = [u.namaTampil, u.username, u.email.isEmpty ? '-' : u.email, p.namaPeran];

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
          Expanded(
            flex: _flex[4],
            child: Text(
              p.namaStatus,
              style: AppTextStyles.body.copyWith(
                fontSize: 14,
                color: p.aktif ? Colors.green.shade700 : Colors.red.shade700,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Lihat detail',
            icon: Icon(Icons.edit_outlined, color: Colors.grey.shade600, size: 20),
            onPressed: () => _bukaForm(data, ubah: p),
          ),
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
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}
