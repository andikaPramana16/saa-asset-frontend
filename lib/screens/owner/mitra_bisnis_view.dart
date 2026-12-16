import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/models/mitra_bisnis.dart';
import 'package:saa_asset_management_frontend/services/mitra_bisnis_service.dart';
import 'package:saa_asset_management_frontend/widgets/filter_laporan.dart';

class MitraBisnisView extends StatefulWidget {
  const MitraBisnisView({super.key});

  @override
  State<MitraBisnisView> createState() => _MitraBisnisViewState();
}

class _MitraBisnisViewState extends State<MitraBisnisView> {
  late Future<({List<MitraBisnis> mitra, List<String> status})> _futureMitra;

  /// Nama status yang dipilih; null berarti "Semua".
  String? _status;

  @override
  void initState() {
    super.initState();
    _futureMitra = _ambil();
  }

  Future<({List<MitraBisnis> mitra, List<String> status})> _ambil() async {
    final r = await Future.wait([
      MitraBisnisService.fetchMitraBisnis(),
      MitraBisnisService.fetchDaftarStatus(),
    ]);
    return (mitra: r[0] as List<MitraBisnis>, status: r[1] as List<String>);
  }

  void _muatUlang() {
    setState(() {
      _futureMitra = _ambil();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.whiteGreen,
      padding: const EdgeInsets.only(left: 32, right: 32, bottom: 32),
      child: FutureBuilder<({List<MitraBisnis> mitra, List<String> status})>(
        future: _futureMitra,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Gagal memuat data mitra bisnis', style: AppTextStyles.bodyBold),
                  const SizedBox(height: 8),
                  Text('${snapshot.error}', style: AppTextStyles.body.copyWith(fontSize: 12)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _muatUlang, child: const Text('Coba lagi')),
                ],
              ),
            );
          }

          final semuaMitra = snapshot.data?.mitra ?? [];
          if (semuaMitra.isEmpty) {
            return Center(child: Text('Belum ada data mitra bisnis', style: AppTextStyles.body));
          }

          // Tombol filter mengikuti tabel status di server, jadi tetap muncul walau belum ada
          // investasi yang memakainya. "Semua" sudah jadi tombol pertama, tidak diulang.
          final daftarStatus = pilihanUnik([
            ...?snapshot.data?.status,
            ...semuaMitra.expand((m) => m.detail.map((d) => d.status)),
          ]).where((s) => s.toLowerCase() != 'semua').toList();
          final daftarMitra = _status == null
              ? semuaMitra
              : semuaMitra.where((m) => m.detail.any((d) => d.status == _status)).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilterButtonGroup(
                pilihan: ['Semua', ...daftarStatus],
                // dibandingkan lewat urutan, bukan nama, supaya status bernama "Semua" tidak bentrok
                terpilih: _status == null ? 0 : daftarStatus.indexOf(_status!) + 1,
                onChanged: (i) => setState(() => _status = i == 0 ? null : daftarStatus[i - 1]),
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                ),
                child: Row(
                  children: [
                    Expanded(flex: 2, child: Text('Nama Investor', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                    Expanded(flex: 2, child: Text('Total Investasi', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                    Expanded(flex: 1, child: Text('Total Lahan', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                    Expanded(flex: 2, child: Text('Status Kontrak', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                    const SizedBox(width: 24),
                  ],
                ),
              ),

              Expanded(
                child: daftarMitra.isEmpty
                    ? Center(child: Text('Tidak ada mitra dengan status ini', style: AppTextStyles.body))
                    : ListView.builder(
                        itemCount: daftarMitra.length,
                        itemBuilder: (context, index) {
                          return ExpandableMitraRow(
                            mitra: daftarMitra[index],
                            isLast: index == daftarMitra.length - 1,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}


class ExpandableMitraRow extends StatefulWidget {
  final MitraBisnis mitra;
  final bool isLast;

  const ExpandableMitraRow({super.key, required this.mitra, this.isLast = false});

  @override
  State<ExpandableMitraRow> createState() => _ExpandableMitraRowState();
}

class _ExpandableMitraRowState extends State<ExpandableMitraRow> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final mitra = widget.mitra;
    final detailLahan = mitra.detail;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: widget.isLast
            ? const BorderRadius.vertical(bottom: Radius.circular(8))
            : BorderRadius.zero,
        border: Border(
          left: BorderSide(color: Colors.grey.shade300),
          right: BorderSide(color: Colors.grey.shade300),
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Row(
                children: [
                  Expanded(flex: 2, child: Text(mitra.nama, style: AppTextStyles.body.copyWith(fontSize: 14))),
                  Expanded(flex: 2, child: Text(mitra.totalInvestasiTampil, style: AppTextStyles.body.copyWith(fontSize: 14))),
                  Expanded(flex: 1, child: Text('${mitra.totalLahan}', style: AppTextStyles.body.copyWith(fontSize: 14))),
                  Expanded(flex: 2, child: Text(mitra.statusKontrak, style: AppTextStyles.body.copyWith(fontSize: 14))),
                  Icon(
                    _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
            ),
          ),

          if (_isExpanded && detailLahan.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(left: 24, right: 24, bottom: 24, top: 8),
              padding: const EdgeInsets.only(left: 12, right: 12, top: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.grey.shade300,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(flex: 2, child: Text('Nama Lahan', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                      Expanded(flex: 2, child: Text('Nominal Investasi', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                      Expanded(flex: 2, child: Text('Status Kontrak', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                      Expanded(flex: 2, child: Text('Dokumen MoU', style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Divider(height: 1, color: Colors.black12),
                  ),

                  ...detailLahan.map((detail) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Row(
                        children: [
                          Expanded(flex: 2, child: Text(detail.namaLahan, style: AppTextStyles.body.copyWith(fontSize: 14))),
                          Expanded(flex: 2, child: Text(detail.nominalTampil, style: AppTextStyles.body.copyWith(fontSize: 14))),
                          Expanded(flex: 2, child: Text(detail.status, style: AppTextStyles.body.copyWith(fontSize: 14))),
                          Expanded(flex: 2, child: Text(detail.dokumen, style: AppTextStyles.body.copyWith(fontSize: 14))),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

          if (_isExpanded && detailLahan.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 24.0),
              child: Text('Belum ada data investasi untuk mitra ini.', style: TextStyle(color: Colors.grey)),
            ),
        ],
      ),
    );
  }
}

/// Tombol pilihan berderet ("Semua" + satu tombol per status).
class FilterButtonGroup extends StatelessWidget {
  final List<String> pilihan;
  final int terpilih;
  final ValueChanged<int> onChanged;

  const FilterButtonGroup({
    super.key,
    required this.pilihan,
    required this.terpilih,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final filters = pilihan;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(filters.length, (index) {
            final isActive = index == terpilih;
            return InkWell(
              onTap: () => onChanged(index),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.darkgreen : Colors.transparent,
                  borderRadius: BorderRadius.horizontal(
                    left: index == 0 ? const Radius.circular(7) : Radius.zero,
                    right: index == filters.length - 1 ? const Radius.circular(7) : Radius.zero,
                  ),
                  border: index != filters.length - 1
                      ? Border(right: BorderSide(color: Colors.grey.shade400))
                      : null,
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
      ),
    );
  }
}
