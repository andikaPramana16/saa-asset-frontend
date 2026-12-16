import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/models/inventaris.dart';
import 'package:saa_asset_management_frontend/models/lahan.dart';
import 'package:saa_asset_management_frontend/services/inventaris_service.dart';
import 'package:saa_asset_management_frontend/widgets/filter_laporan.dart';

class InventarisLahanView extends StatefulWidget {
  final Lahan lahan;

  const InventarisLahanView({super.key, required this.lahan});

  @override
  State<InventarisLahanView> createState() => _InventarisLahanViewState();
}

class _InventarisLahanViewState extends State<InventarisLahanView> {
  int _selectedFilterIndex = 0;
  String? _kategori;
  late Future<List<ItemInventaris>> _futureInventaris;

  @override
  void initState() {
    super.initState();
    _futureInventaris = InventarisService.fetchInventaris(widget.lahan.id);
  }

  void _muatUlang() {
    setState(() {
      _futureInventaris = InventarisService.fetchInventaris(widget.lahan.id);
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
          Text('Inventaris Lahan', style: AppTextStyles.heading3Bold),
          const SizedBox(height: 4),
          Text(widget.lahan.namaLahan, style: AppTextStyles.subHeading),
          const SizedBox(height: 24),
          
          Expanded(
            child: FutureBuilder<List<ItemInventaris>>(
              future: _futureInventaris,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Gagal memuat inventaris', style: AppTextStyles.bodyBold),
                        const SizedBox(height: 8),
                        Text('${snapshot.error}', style: AppTextStyles.body.copyWith(fontSize: 12)),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _muatUlang, child: const Text('Coba lagi')),
                      ],
                    ),
                  );
                }

                final semua = snapshot.data ?? [];
                final sesuaiTipe = semua.where((i) => _selectedFilterIndex == 0 ? i.isMaterial : i.isAset).toList();
                final tampil = sesuaiTipe.where((i) => cocokPilihan(_kategori, i.kategori)).toList();

                return Column(
                  children: [
                    Row(
                      children: [
                        _buildFilterGroup(),
                        const SizedBox(width: 16),
                        FilterDropdown(
                          label: 'Kategori',
                          pilihan: pilihanUnik(sesuaiTipe.map((i) => i.kategori)),
                          nilai: _kategori,
                          onChanged: (v) => setState(() => _kategori = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    Expanded(
                      child: tampil.isEmpty
                          ? Center(
                              child: Text(
                                sesuaiTipe.isEmpty ? 'Belum ada inventaris untuk lahan ini' : 'Tidak ada item di kategori ini',
                                style: AppTextStyles.body,
                              ),
                            )
                          : (_selectedFilterIndex == 0 ? _buildTabelMaterial(tampil) : _buildTabelMesin(tampil)),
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

  Widget _buildFilterGroup() {
    final List<String> filters = ['Stok Material', 'Aset Mesin & Alat Berat'];
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(filters.length, (index) {
          final isActive = _selectedFilterIndex == index;
          return InkWell(
            onTap: () => setState(() {
              _selectedFilterIndex = index;
              _kategori = null; // kategori material dan aset berbeda
            }),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? AppColors.darkgreen : Colors.transparent,
                borderRadius: BorderRadius.horizontal(
                  left: index == 0 ? const Radius.circular(7) : Radius.zero,
                  right: index == filters.length - 1 ? const Radius.circular(7) : Radius.zero,
                ),
                border: index == 0 ? Border(right: BorderSide(color: Colors.grey.shade400)) : null,
              ),
              child: Text(
                filters[index],
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey.shade600,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTabelMaterial(List<ItemInventaris> daftar) {
    return Column(
      children: [
        _buildTableHeader(['Nama Item', 'Kategori', 'Sisa Stok Terakhir', 'Satuan']),
        Expanded(
          child: ListView.builder(
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final data = daftar[index];
              final isLast = index == daftar.length - 1;
              return InkWell(
                onTap: () => _openSideDrawerMaterial(context, data),
                child: Container(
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
                      Expanded(flex: 2, child: Text(data.nama, style: AppTextStyles.body.copyWith(fontSize: 14))),
                      Expanded(flex: 2, child: Text(data.kategori, style: AppTextStyles.body.copyWith(fontSize: 14))),
                      Expanded(flex: 2, child: Text(data.stokTampil, style: AppTextStyles.body.copyWith(fontSize: 14))),
                      Expanded(flex: 2, child: Text(data.satuan.isEmpty ? '-' : data.satuan, style: AppTextStyles.body.copyWith(fontSize: 14))),
                      Icon(Icons.keyboard_arrow_right, color: Colors.grey.shade600),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openSideDrawerMaterial(BuildContext context, ItemInventaris data) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'SideDrawer',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 400,
              height: double.infinity,
              color: AppColors.darkgreen, // Hijau Gelap
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  Center(
                    child: Column(
                      children: [
                        Text('Detil Material', style: AppTextStyles.bodyBold.copyWith(color: Colors.white, fontSize: 18)),
                        const SizedBox(height: 24),
                        Text(data.nama, style: AppTextStyles.bodyBold.copyWith(color: Colors.white, fontSize: 16)),
                        const SizedBox(height: 8),
                        Text('Sisa Stok Saat Ini:\n${data.stokTampil} ${data.satuan}', 
                            textAlign: TextAlign.center, style: AppTextStyles.body.copyWith(color: Colors.white)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Center(child: Text('Riwayat Mutasi Stok', style: AppTextStyles.bodyBold.copyWith(color: Colors.white, fontSize: 16))),
                  const SizedBox(height: 24),
                  ...(data.riwayat.map((riwayat) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(ItemInventaris.formatTanggal(riwayat.tanggal), style: AppTextStyles.bodyBold.copyWith(color: Colors.white)),
                                Text(riwayat.jenis, style: AppTextStyles.bodyBold.copyWith(color: Colors.white)),
                                Text(riwayat.keterangan, style: AppTextStyles.body.copyWith(color: Colors.white70, fontSize: 12)),
                              ],
                            ),
                          ),
                          Text('${riwayat.masuk ? '+' : '-'}${ItemInventaris.formatAngka(riwayat.jumlah)} ${data.satuan}', style: AppTextStyles.body.copyWith(color: Colors.white)),
                        ],
                      ),
                    );
                  })),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(animation),
          child: child,
        );
      },
    );
  }

  Widget _buildTabelMesin(List<ItemInventaris> daftar) {
    return Column(
      children: [
        _buildTableHeader(['Nama Item', 'Kategori', 'Status Saat Ini', 'Update Terakhir']),
        Expanded(
          child: ListView.builder(
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final data = daftar[index];
              final isLast = index == daftar.length - 1;
              return ExpandableMesinRow(data: data, isLast: isLast);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTableHeader(List<String> columns) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(
        children: [
          ...columns.map((col) => Expanded(flex: 2, child: Text(col, style: AppTextStyles.bodyBold.copyWith(fontSize: 14)))),
          const SizedBox(width: 24),
        ],
      ),
    );
  }
}

class ExpandableMesinRow extends StatefulWidget {
  final ItemInventaris data;
  final bool isLast;

  const ExpandableMesinRow({super.key, required this.data, this.isLast = false});

  @override
  State<ExpandableMesinRow> createState() => _ExpandableMesinRowState();
}

class _ExpandableMesinRowState extends State<ExpandableMesinRow> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final List<InspeksiAlat> inspeksi = widget.data.inspeksi;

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
                  Expanded(flex: 2, child: Text(widget.data.nama, style: AppTextStyles.body.copyWith(fontSize: 14))),
                  Expanded(flex: 2, child: Text(widget.data.kategori, style: AppTextStyles.body.copyWith(fontSize: 14))),
                  Expanded(flex: 2, child: Text(widget.data.statusSaatIni, style: AppTextStyles.body.copyWith(fontSize: 14))),
                  Expanded(flex: 2, child: Text(ItemInventaris.formatTanggal(widget.data.updateTerakhir), style: AppTextStyles.body.copyWith(fontSize: 14))),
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
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(flex: 2, child: Text('Tanggal Inspeksi', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                      Expanded(flex: 2, child: Text('Status Kondisi', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                      Expanded(flex: 3, child: Text('Catatan / Temuan Fisik', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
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
                          Expanded(flex: 3, child: Text(item.catatan, style: AppTextStyles.body.copyWith(fontSize: 14))),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
        ],
      ),
    );
  }
}