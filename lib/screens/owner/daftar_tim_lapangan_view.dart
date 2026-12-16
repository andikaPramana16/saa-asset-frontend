import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/models/tim_lapangan.dart';
import 'package:saa_asset_management_frontend/services/tim_lapangan_service.dart';

class DaftarTimLapanganView extends StatefulWidget {
  const DaftarTimLapanganView({super.key});

  @override
  State<DaftarTimLapanganView> createState() => _DaftarTimLapanganViewState();
}

class _DaftarTimLapanganViewState extends State<DaftarTimLapanganView> {
  late Future<List<TimLapangan>> _futureTim;

  @override
  void initState() {
    super.initState();
    _futureTim = TimLapanganService.fetchTimLapangan();
  }

  void _muatUlang() {
    setState(() {
      _futureTim = TimLapanganService.fetchTimLapangan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.whiteGreen,
      child: FutureBuilder<List<TimLapangan>>(
        future: _futureTim,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Gagal memuat data tim lapangan', style: AppTextStyles.bodyBold),
                  const SizedBox(height: 8),
                  Text('${snapshot.error}', style: AppTextStyles.body.copyWith(fontSize: 12)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _muatUlang, child: const Text('Coba lagi')),
                ],
              ),
            );
          }

          final daftarTim = snapshot.data ?? [];
          if (daftarTim.isEmpty) {
            return Center(child: Text('Belum ada data tim lapangan', style: AppTextStyles.body));
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(left: 32, right: 32, bottom: 32),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: daftarTim.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 24,
                  mainAxisSpacing: 24,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, index) {
                  final data = daftarTim[index];
                  return InkWell(
                    onTap: () => _showDetailModal(context, data),
                    borderRadius: BorderRadius.circular(16),
                    child: _buildPJCard(data),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPJCard(TimLapangan data) {
    final isActive = data.aktif;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [AppShadow.shadow1] 
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.darkgreen, 
              borderRadius: BorderRadius.circular(16),
            ),
            child: Image.asset(data.gambar),
          ),
        
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.nama,
                    style: AppTextStyles.bodyBold.copyWith(fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Text( 
                    'Total lahan dikelola : ${data.totalLahan}',
                    style: AppTextStyles.body.copyWith(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFFE8F5E9) : AppColors.textDark.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      data.status,
                      style: AppTextStyles.body.copyWith(fontSize: 10, color: AppColors.darkgreen),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailModal(BuildContext context, TimLapangan data) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.4), 
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Dialog(
            backgroundColor: Colors.transparent, 
            elevation: 0,
            child: _buildModalContent(context, data),
          ),
        );
      },
    );
  }

  Widget _buildModalContent(BuildContext context, TimLapangan data) {
    return Container(
      width: 400,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 140,
            decoration: const BoxDecoration(
              color: AppColors.darkgreen,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          ),
          
          Positioned(
            top: 16, right: 16,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              child: SvgPicture.asset(
                      'assets/icons/ic_close.svg',
                      width: 24,
                      colorFilter: const ColorFilter.mode(
                        AppColors.white,
                        BlendMode.srcIn,
                      ),
                    ),
            ),
          ),
          
          const Positioned(
            top: 24, left: 0, right: 0,
            child: Center(
              child: Text('Detail Penanggungjawab', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 200, left: 32, right: 32, bottom: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min, 
              children: [
                Text(data.nama, style: AppTextStyles.heading2.copyWith(fontSize: 16)),
                const SizedBox(height: 24),
                
                Table(
                  columnWidths: const {
                    0: FixedColumnWidth(110), 
                    1: FlexColumnWidth(),
                  },
                  children: [
                    _buildTableRow('Email', data.emailTampil),
                    _buildTableRow('Nomor Kontak', data.kontakTampil),
                    _buildTableRow('NIK', data.nikTampil),
                  ],
                ),
                
                const SizedBox(height: 24),
                Text('Lahan Yang di Kelola', style: AppTextStyles.bodyBold.copyWith(fontSize: 13)),
                const SizedBox(height: 12),
                
                if (data.lahanDikelola.isEmpty)
                  Text('Belum mengelola lahan', style: AppTextStyles.body.copyWith(fontSize: 12, color: Colors.grey.shade700))
                else
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: data.lahanDikelola.map((lahan) {
                      return Container(
                        width: 150,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.darkgreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(child: Text(lahan, style: const TextStyle(color: Colors.white, fontSize: 12))),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),

          Positioned(
            top: 80, 
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.khaki, 
                  image: DecorationImage(
                    image: AssetImage(data.gambar),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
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