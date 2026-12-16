import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/models/informasi_investasi.dart';
import 'package:saa_asset_management_frontend/models/kondisi_lingkungan.dart';
import 'package:saa_asset_management_frontend/models/lahan.dart';
import 'package:saa_asset_management_frontend/models/progress_tracking.dart';
import 'package:saa_asset_management_frontend/screens/owner/inventaris_lahan_view.dart';
import 'package:saa_asset_management_frontend/services/investasi_service.dart';
import 'package:saa_asset_management_frontend/services/progress_service.dart';

class DetilLahanView extends StatelessWidget {
  final Lahan? lahan;
  final VoidCallback? onInventarisTapped;
  final VoidCallback? onLogAktivitasTapped;

  const DetilLahanView({super.key, this.lahan, this.onInventarisTapped, this.onLogAktivitasTapped});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.whiteGreen,
      padding: const EdgeInsets.only(left: 32, right: 32, bottom: 32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KIRI: Gambar Lahan 
          Expanded(
            flex: 4,
            child: _buildImageSection(context),
          ),
          
          const SizedBox(width: 24),
          
          // KANAN
          Expanded(
            flex: 6,
            child: Row(
              children: [
                // KOLOM 1
                Expanded(
                  child: Column(
                    children: [
                      Expanded(flex: 2, child: _buildTextCard('Lokasi', lahan?.alamat ?? '-')),
                      const SizedBox(height: 16),
                      Expanded(flex: 2, child: _buildTextCard('Koordinat', lahan?.koordinatTampil ?? '-')),
                      const SizedBox(height: 16),
                      Expanded(flex: 3, child: _buildStatCard('assets/icons/ic_kelembaban.svg', 'Kelembaban', _angka(lahan?.kondisi?.kelembapanTanah), lahan?.kondisi == null ? '' : '%')),
                      const SizedBox(height: 16),
                      Expanded(flex: 3, child: _buildStatCard('assets/icons/ic_ph.svg', 'pH Level', _angka(lahan?.kondisi?.nilaiPh), '')),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                
                // KOLOM 2
                Expanded(
                  child: Column(
                    children: [
                      Expanded(flex: 2, child: _buildTextCard('Luas', lahan?.luasLahanTampil ?? '-')),
                      const SizedBox(height: 16),
                      Expanded(flex: 2, child: _buildTextCard('Estimasi Nilai Lahan', lahan?.nilaiLahanTampil ?? '-', iconPath: 'assets/icons/ic_nilailahan.svg')),
                      const SizedBox(height: 16),
                      Expanded(flex: 3, child: _buildStatCard('assets/icons/ic_suhu.svg', 'Temperatur', _angka(lahan?.kondisi?.suhuTanah), lahan?.kondisi == null ? '' : '°C')),
                      const SizedBox(height: 16),
                      Expanded(flex: 3, child: _KomoditasCard(komoditasData: lahan?.komoditas)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                
                // KOLOM 3
                Expanded(
                  child: Column(
                    children: [
                      Expanded(flex: 1, child: _buildActionCard('assets/icons/ic_inventory.svg', 'Inventaris Lahan', onTap: onInventarisTapped)),
                      const SizedBox(height: 16),
                      Expanded(flex: 1, child: _buildActionCard('assets/icons/ic_progresstracking.svg', 'Progress Tracking', onTap: () => _showProgressModal(context),)),
                      const SizedBox(height: 16),
                      Expanded(flex: 1, child: _buildActionCard('assets/icons/ic_logaktivitas.svg', 'Log aktivitas', onTap: onLogAktivitasTapped)),
                      const SizedBox(height: 16),
                      Expanded(flex: 7, child: _buildPICCard(lahan?.namaPenanggungJawab ?? 'Belum ada PIC')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            lahan?.gambar ?? 'assets/images/lahan_dummy.png', 
            fit: BoxFit.fitWidth,
          ),
          Positioned(
            bottom: 0, left: 0, right: 0, height: 150,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter, end: Alignment.topCenter,
                  colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            top: 24, right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Text('Masa Tanam', style: AppTextStyles.bodyBold),
            ),
          ),
          Positioned(
            bottom: 24, left: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lahan?.namaLahan ?? 'Nama Lahan', style: AppTextStyles.heading3Bold.copyWith(color: Colors.white)),
                Text(lahan?.alamat ?? 'Lokasi', style: AppTextStyles.heading3.copyWith(color: Colors.white70)),
              ],
            ),
          ),
          Positioned(
            bottom: 24, right: 24,
            child: InkWell(
              onTap: () => _showInvestasiModal(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                child: Text('Informasi Investasi', style: AppTextStyles.bodyBold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextCard(String title, String value, {String? iconPath}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), 
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center, 
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (iconPath != null) ...[
            SvgPicture.asset(
              iconPath,
              width: 25,
              colorFilter: ColorFilter.mode(AppColors.darkgreen, BlendMode.srcIn),
            ),
            const SizedBox(height: 2), 
          ],
          Text(title, style: AppTextStyles.bodyBold),
          const SizedBox(height: 2), 
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Text(value, style: AppTextStyles.subBody.copyWith(color: Colors.grey.shade700)),
            ),
          ),
        ],
      ),
    );
  }

  String _angka(double? nilai) => nilai == null ? '-' : KondisiLingkungan.formatAngka(nilai);

  Widget _buildStatCard(String iconPath, String title, String value, String unit) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
              iconPath,
              width: 25,
              colorFilter: ColorFilter.mode(AppColors.darkgreen, BlendMode.srcIn),
            ),
          const SizedBox(height: 4),
          Text(title, style: AppTextStyles.bodyBold),
          const Spacer(), 
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: AppTextStyles.heading2Bold.copyWith(fontSize: 42, color: AppColors.darkgreen)),
              Text(unit, style: AppTextStyles.heading2Bold.copyWith(fontSize: 42, color: AppColors.darkgreen)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String iconPath, String title, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap, 
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            SvgPicture.asset(
                iconPath,
                width: 25,
                colorFilter: ColorFilter.mode(AppColors.darkgreen, BlendMode.srcIn),
              ),
            const SizedBox(width: 12),
            Text(title, style: AppTextStyles.bodyBold),
          ],
        ),
      ),
    );
  }

  Widget _buildPICCard(String picName) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SvgPicture.asset(
                  'assets/icons/ic_penanggungjawab.svg',
                  width: 20,
                  colorFilter: ColorFilter.mode(AppColors.darkgreen, BlendMode.srcIn),
                ),
                const SizedBox(height: 4),
                Text('Penanggungjawab', style: AppTextStyles.bodyBold),
                Text(picName, style: AppTextStyles.subBody.copyWith(color: Colors.grey.shade600)),
              ],
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
              child: Image.asset('assets/images/pegawai_dummy.png', width: double.infinity, fit: BoxFit.cover), 
            ),
          ),
        ],
      ),
    );
  }

  void _showInvestasiModal(BuildContext context) {
    final lahanTerpilih = lahan;
    if (lahanTerpilih == null) return;

    // dibuat sekali di sini supaya data tidak diambil ulang setiap modal dibangun ulang
    final futureInvestasi = InvestasiService.fetchInformasi(lahanTerpilih);

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.4), 
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Dialog(
            backgroundColor: Colors.transparent, 
            elevation: 0,
            child: _buildInvestasiModalContent(context, futureInvestasi),
          ),
        );
      },
    );
  }

  Widget _buildInvestasiModalContent(BuildContext context, Future<InformasiInvestasi> futureInvestasi) {

    return Container(
      width: 450, 
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, 
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Informasi Investasi', style: AppTextStyles.heading2Bold.copyWith(fontSize: 18, color: AppColors.darkgreen)),
              InkWell(
                onTap: () => Navigator.pop(context),
                child: SvgPicture.asset(
                  'assets/icons/ic_close.svg',
                  width: 24,
                  colorFilter: ColorFilter.mode(Colors.grey.shade600, BlendMode.srcIn),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          FutureBuilder<InformasiInvestasi>(
            future: futureInvestasi,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
              }
              if (snapshot.hasError) {
                return Text(
                  'Gagal memuat informasi investasi\n${snapshot.error}',
                  style: AppTextStyles.body.copyWith(fontSize: 12),
                );
              }
              final info = snapshot.data!;
              return Table(
            columnWidths: const {
              0: FixedColumnWidth(170), 
              1: FlexColumnWidth(),
            },
            children: [
              _buildTableRow('Status Pendanaan', info.status),
              _buildTableRow('Nama Investor', info.namaInvestor),
              _buildTableRow('Nominal Investasi Masuk', info.nominalTampil),
              _buildTableRow('Dokumen Kontrak', info.dokumen),
            ],
          );
            },
          ),
        ],
      ),
    );
  }

  void _showProgressModal(BuildContext context) {
    final lahanTerpilih = lahan;
    if (lahanTerpilih == null) return;

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.4), 
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Dialog(
            backgroundColor: Colors.transparent, 
            elevation: 0,
            child: ProgressTrackingModal(lahan: lahanTerpilih),
          ),
        );
      },
    );
  }

  TableRow _buildTableRow(String label, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(label, style: AppTextStyles.body.copyWith(color: Colors.grey.shade700, fontSize: 12)),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(': $value', style: AppTextStyles.body.copyWith(color: Colors.grey.shade800, fontSize: 12)),
        ),
      ],
    );
  }
}

class _KomoditasCard extends StatefulWidget {
  final List<Komoditas>? komoditasData;

  const _KomoditasCard({this.komoditasData});

  @override
  State<_KomoditasCard> createState() => _KomoditasCardState();
}

class _KomoditasCardState extends State<_KomoditasCard> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Komoditas> activeList = (widget.komoditasData != null && widget.komoditasData!.isNotEmpty)
        ? widget.komoditasData!
        : [const Komoditas(nama: 'Data Kosong', persentase: '0%')];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            'assets/icons/ic_komoditas.svg',
            width: 25,
            colorFilter: ColorFilter.mode(AppColors.darkgreen, BlendMode.srcIn),
          ),
          const SizedBox(height: 2),
          Text('Komoditas', style: AppTextStyles.bodyBold),
          
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemCount: activeList.length,
              itemBuilder: (context, index) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(activeList[index].nama, style: AppTextStyles.body ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        activeList[index].persentase, 
                        style: AppTextStyles.heading2Bold.copyWith(fontSize: 36, color: AppColors.darkgreen),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          
          const SizedBox(height: 4), 
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              activeList.length, 
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _currentIndex == index ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _currentIndex == index ? AppColors.darkgreen : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProgressTrackingModal extends StatefulWidget {
  final Lahan lahan;

  const ProgressTrackingModal({super.key, required this.lahan});

  @override
  State<ProgressTrackingModal> createState() => _ProgressTrackingModalState();
}

class _ProgressTrackingModalState extends State<ProgressTrackingModal> {
  late Future<List<BlokProgress>> _futureProgress;
  int _selectedBlokIndex = 0;
  int _selectedPeriodeIndex = 0;

  @override
  void initState() {
    super.initState();
    _futureProgress = ProgressService.fetchProgress(widget.lahan);
  }

  void _muatUlang() {
    setState(() {
      _selectedBlokIndex = 0;
      _selectedPeriodeIndex = 0;
      _futureProgress = ProgressService.fetchProgress(widget.lahan);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 450,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Progress Tracking - ${widget.lahan.namaLahan}',
                  style: AppTextStyles.heading3Bold.copyWith(fontSize: 16),
                ),
              ),
              InkWell(
                onTap: () => Navigator.pop(context),
                child: Icon(Icons.close_rounded, color: Colors.grey.shade600, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 24),

          FutureBuilder<List<BlokProgress>>(
            future: _futureProgress,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 160, child: Center(child: CircularProgressIndicator()));
              }

              if (snapshot.hasError) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Gagal memuat progress tracking', style: AppTextStyles.bodyBold),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}', style: AppTextStyles.body.copyWith(fontSize: 12)),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: _muatUlang, child: const Text('Coba lagi')),
                  ],
                );
              }

              final daftarBlok = snapshot.data ?? [];
              if (daftarBlok.isEmpty) {
                return Text('Belum ada blok lahan di lahan ini', style: AppTextStyles.body);
              }

              return _buildIsi(daftarBlok);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildIsi(List<BlokProgress> daftarBlok) {
    final blok = daftarBlok[_selectedBlokIndex];
    final periode = blok.periode;
    final periodeTerpilih = periode.isEmpty ? null : periode[_selectedPeriodeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(daftarBlok.length, (index) {
                final isActive = _selectedBlokIndex == index;
                return InkWell(
                  onTap: () => setState(() {
                    _selectedBlokIndex = index;
                    _selectedPeriodeIndex = 0;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.darkgreen : Colors.transparent,
                      borderRadius: BorderRadius.horizontal(
                        left: index == 0 ? const Radius.circular(3) : Radius.zero,
                        right: index == daftarBlok.length - 1 ? const Radius.circular(3) : Radius.zero,
                      ),
                      border: index != daftarBlok.length - 1
                          ? Border(right: BorderSide(color: Colors.grey.shade400))
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(
                          daftarBlok[index].namaBlok,
                          style: TextStyle(
                            color: isActive ? Colors.white : Colors.grey.shade600,
                            fontSize: 13,
                            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        if (daftarBlok[index].komoditas != '-')
                          Text(
                            daftarBlok[index].komoditas,
                            style: TextStyle(
                              color: isActive ? Colors.white70 : Colors.grey.shade500,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 24),

        Text('Periode', style: AppTextStyles.bodyBold.copyWith(fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          width: 260,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(4),
          ),
          child: periode.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('Belum ada siklus tanam', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                )
              : DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedPeriodeIndex,
                    isExpanded: true,
                    icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600, size: 16),
                    style: TextStyle(color: Colors.grey.shade800, fontSize: 12),
                    items: List.generate(
                      periode.length,
                      (i) => DropdownMenuItem(value: i, child: Text(periode[i].label)),
                    ),
                    onChanged: (i) => setState(() => _selectedPeriodeIndex = i ?? 0),
                  ),
                ),
        ),
        const SizedBox(height: 48),

        _buildTimelineBar(periodeTerpilih?.tahap ?? List.filled(PeriodeTanam.labelTahap.length, StatusTahap.belum)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTimelineBar(List<StatusTahap> tahap) {
    final children = <Widget>[];
    for (var i = 0; i < PeriodeTanam.labelTahap.length; i++) {
      if (i > 0) {
        // garis ke tahap ini penuh kalau tahap tersebut sudah tercapai
        children.add(_buildTimelineConnector(tahap[i] != StatusTahap.belum));
      }
      children.add(_buildTimelineStep(PeriodeTanam.labelTahap[i], tahap[i]));
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }

  Widget _buildTimelineStep(String label, StatusTahap status) {
    final Color dotColor;
    switch (status) {
      case StatusTahap.aktif:
        dotColor = const Color(0xFFC0CA33);
      case StatusTahap.selesai:
        dotColor = AppColors.darkgreen;
      case StatusTahap.belum:
        dotColor = Colors.grey.shade400;
    }

    return Column(
      children: [
        Container(
          width: 14, height: 14,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTextStyles.body.copyWith(
            fontSize: 13,
            color: status == StatusTahap.belum ? Colors.grey.shade700 : AppColors.darkgreen,
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineConnector(bool isSolid) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24.0, left: 8, right: 8),
        child: Container(
          height: 1,
          color: isSolid ? AppColors.darkgreen : Colors.transparent,
          child: !isSolid ? LayoutBuilder(
            builder: (context, constraints) {
              return Flex(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                direction: Axis.horizontal,
                children: List.generate(
                  (constraints.constrainWidth() / 4).floor(),
                  (_) => const SizedBox(width: 2, height: 1, child: DecoratedBox(decoration: BoxDecoration(color: Colors.grey))),
                ),
              );
            },
          ) : null,
        ),
      ),
    );
  }
}
