import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';

/// "penanggung jawab" -> "Penanggung Jawab"
String judulKata(String teks) => teks
    .trim()
    .split(RegExp(r'\s+'))
    .where((k) => k.isNotEmpty)
    .map((k) => k[0].toUpperCase() + k.substring(1))
    .join(' ');

/// Kotak peringatan oranye untuk hal yang belum bisa dipakai karena menunggu backend
/// atau fitur lain. Isinya jadi catatan tindak lanjut di layar.
class CatatanBackend extends StatelessWidget {
  final String judul;
  final List<String> butir;

  const CatatanBackend({super.key, this.judul = 'Belum bisa disimpan', required this.butir});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        border: Border.all(color: Colors.orange.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: Colors.orange.shade800),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul, style: AppTextStyles.bodyBold.copyWith(fontSize: 12, color: Colors.orange.shade900)),
                const SizedBox(height: 4),
                for (final b in butir)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('• $b', style: AppTextStyles.body.copyWith(fontSize: 12, color: Colors.orange.shade900)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol hijau seperti tombol Export / Tambah di halaman owner. [onTap] null = nonaktif.
class TombolHijau extends StatelessWidget {
  final String label;
  final IconData? ikon;
  final VoidCallback? onTap;
  final String? petunjuk;

  const TombolHijau({super.key, required this.label, this.ikon, this.onTap, this.petunjuk});

  @override
  Widget build(BuildContext context) {
    final aktif = onTap != null;

    final tombol = InkWell(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: aktif ? AppColors.darkgreen : Colors.grey.shade400,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ikon != null) ...[Icon(ikon, color: Colors.white, size: 18), const SizedBox(width: 8)],
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );

    return petunjuk == null ? tombol : Tooltip(message: petunjuk!, child: tombol);
  }
}

/// Dekorasi kolom isian seragam untuk semua formulir admin.
InputDecoration dekorInput(String label, {String? bantuan, Widget? akhiran}) => InputDecoration(
      labelText: label,
      helperText: bantuan,
      helperMaxLines: 2,
      suffixIcon: akhiran,
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.darkgreen, width: 2),
      ),
    );

/// Kartu putih berbingkai untuk mengelompokkan isi formulir.
class KartuPutih extends StatelessWidget {
  final String? judul;
  final Widget child;

  const KartuPutih({super.key, this.judul, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (judul != null) ...[
            Text(judul!, style: AppTextStyles.bodyBold.copyWith(fontSize: 16)),
            const SizedBox(height: 16),
          ],
          child,
        ],
      ),
    );
  }
}

/// Tabel gaya owner: header putih, baris putih berbingkai, sudut bawah membulat.
/// [aksi] (opsional) adalah widget di ujung kanan tiap baris, mis. ikon edit.
class TabelData extends StatelessWidget {
  final List<String> kolom;
  final List<int> flex;
  final List<List<String>> baris;
  final List<Widget Function(BuildContext)>? aksi;
  final String pesanKosong;

  const TabelData({
    super.key,
    required this.kolom,
    required this.flex,
    required this.baris,
    this.aksi,
    required this.pesanKosong,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Row(
            children: [
              for (var i = 0; i < kolom.length; i++)
                Expanded(flex: flex[i], child: Text(kolom[i], style: AppTextStyles.bodyBold.copyWith(fontSize: 14))),
              if (aksi != null) const SizedBox(width: 48),
            ],
          ),
        ),
        Expanded(
          child: baris.isEmpty
              ? Center(child: Text(pesanKosong, style: AppTextStyles.body))
              : ListView.builder(
                  itemCount: baris.length,
                  itemBuilder: (context, index) {
                    final isLast = index == baris.length - 1;
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: aksi == null ? 10 : 2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: isLast ? const BorderRadius.vertical(bottom: Radius.circular(8)) : BorderRadius.zero,
                        border: Border(
                          left: BorderSide(color: Colors.grey.shade300),
                          right: BorderSide(color: Colors.grey.shade300),
                          bottom: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Row(
                        children: [
                          for (var i = 0; i < kolom.length; i++)
                            Expanded(
                              flex: flex[i],
                              child: Text(baris[index][i], style: AppTextStyles.body.copyWith(fontSize: 14)),
                            ),
                          if (aksi != null) aksi![index](context),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Tab berderet bergaya owner (dipakai Manajemen Kemitraan).
class TabPilihan extends StatelessWidget {
  final List<String> judul;
  final int terpilih;
  final ValueChanged<int> onChanged;

  const TabPilihan({super.key, required this.judul, required this.terpilih, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(judul.length, (index) {
          final isActive = terpilih == index;
          return InkWell(
            onTap: () => onChanged(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? AppColors.darkgreen : Colors.transparent,
                borderRadius: BorderRadius.horizontal(
                  left: index == 0 ? const Radius.circular(7) : Radius.zero,
                  right: index == judul.length - 1 ? const Radius.circular(7) : Radius.zero,
                ),
                border: index != judul.length - 1 ? Border(right: BorderSide(color: Colors.grey.shade400)) : null,
              ),
              child: Text(
                judul[index],
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey.shade600,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
