import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';

/// Nilai unik dari satu kolom, urut abjad. Nilai kosong dan "-" tidak dijadikan pilihan.
List<String> pilihanUnik(Iterable<String> nilai) {
  final unik = nilai.where((v) => v.isNotEmpty && v != '-').toSet().toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return unik;
}

/// True kalau tidak ada pilihan (null = "Semua") atau [nilai] sama dengan pilihan.
bool cocokPilihan(String? pilihan, String nilai) => pilihan == null || pilihan == nilai;

/// True kalau tidak ada rentang, atau [tanggal] jatuh di dalamnya (hari terakhir ikut).
/// Baris tanpa tanggal tidak lolos saat rentang dipilih.
bool dalamRentang(DateTime? tanggal, DateTimeRange? rentang) {
  if (rentang == null) return true;
  if (tanggal == null) return false;
  final awal = DateTime(rentang.start.year, rentang.start.month, rentang.start.day);
  final akhir = DateTime(rentang.end.year, rentang.end.month, rentang.end.day).add(const Duration(days: 1));
  return !tanggal.isBefore(awal) && tanggal.isBefore(akhir);
}

/// Kotak berbingkai yang dipakai semua filter supaya tinggi dan gayanya seragam.
class _KotakFilter extends StatelessWidget {
  final double width;
  final bool aktif;
  final Widget child;

  const _KotakFilter({required this.width, required this.aktif, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: aktif ? AppColors.darkgreen : Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }
}

/// Dropdown pilihan. [nilai] null berarti "Semua".
class FilterDropdown extends StatelessWidget {
  final String label;
  final List<String> pilihan;
  final String? nilai;
  final ValueChanged<String?> onChanged;
  final double width;

  const FilterDropdown({
    super.key,
    required this.label,
    required this.pilihan,
    required this.nilai,
    required this.onChanged,
    this.width = 160,
  });

  static const _semua = '\u0000semua';

  @override
  Widget build(BuildContext context) {
    final aktif = nilai != null;

    return PopupMenuButton<String>(
      tooltip: '',
      offset: const Offset(0, 44),
      onSelected: (v) => onChanged(v == _semua ? null : v),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _semua,
          child: Text('Semua $label', style: TextStyle(fontWeight: aktif ? FontWeight.normal : FontWeight.bold)),
        ),
        for (final p in pilihan)
          PopupMenuItem(
            value: p,
            child: Text(p, style: TextStyle(fontWeight: p == nilai ? FontWeight.bold : FontWeight.normal)),
          ),
      ],
      child: _KotakFilter(
        width: width,
        aktif: aktif,
        child: Row(
          children: [
            Expanded(
              child: Text(
                nilai ?? label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: aktif ? AppColors.darkgreen : Colors.grey.shade600,
                  fontWeight: aktif ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
            ),
            Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600, size: 18),
          ],
        ),
      ),
    );
  }
}

/// Filter rentang tanggal. Setelah dipilih, ikon kalender berubah jadi tombol hapus.
class FilterTanggal extends StatelessWidget {
  final DateTimeRange? nilai;
  final ValueChanged<DateTimeRange?> onChanged;
  final double width;

  const FilterTanggal({super.key, required this.nilai, required this.onChanged, this.width = 190});

  static String _pendek(DateTime d) {
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(d.day)}/${dua(d.month)}/${dua(d.year % 100)}';
  }

  Future<void> _pilih(BuildContext context) async {
    final hasil = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: nilai,
      helpText: 'Pilih rentang tanggal',
      saveText: 'Terapkan',
    );
    if (hasil != null) onChanged(hasil);
  }

  @override
  Widget build(BuildContext context) {
    final aktif = nilai != null;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _pilih(context),
      child: _KotakFilter(
        width: width,
        aktif: aktif,
        child: Row(
          children: [
            Expanded(
              child: Text(
                aktif ? '${_pendek(nilai!.start)} - ${_pendek(nilai!.end)}' : 'Tanggal',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: aktif ? AppColors.darkgreen : Colors.grey.shade600,
                  fontWeight: aktif ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
            ),
            aktif
                ? InkWell(
                    onTap: () => onChanged(null),
                    child: Icon(Icons.close_rounded, color: Colors.grey.shade600, size: 18),
                  )
                : Icon(Icons.calendar_today_outlined, color: Colors.grey.shade600, size: 16),
          ],
        ),
      ),
    );
  }
}

/// Tombol Export (belum terhubung ke apa pun).
class TombolExport extends StatelessWidget {
  final VoidCallback? onTap;

  const TombolExport({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(color: AppColors.darkgreen, borderRadius: BorderRadius.circular(8)),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Export', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            SizedBox(width: 8),
            Icon(Icons.file_upload_outlined, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }
}

/// Deretan filter di kiri (turun ke baris baru kalau layar sempit) dan aksi di kanan.
class BarisFilter extends StatelessWidget {
  final List<Widget> filter;
  final Widget? aksi;

  const BarisFilter({super.key, required this.filter, this.aksi});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Wrap(spacing: 12, runSpacing: 12, children: filter)),
        if (aksi != null) ...[const SizedBox(width: 16), aksi!],
      ],
    );
  }
}
