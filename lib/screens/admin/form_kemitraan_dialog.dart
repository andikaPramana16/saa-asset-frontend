import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/models/lahan.dart';
import 'package:saa_asset_management_frontend/services/kemitraan_service.dart';
import 'package:saa_asset_management_frontend/widgets/admin_ui.dart';

/// Kerangka dialog formulir admin: judul, catatan, isi, dan tombol (Simpan belum aktif).
class _KerangkaDialog extends StatelessWidget {
  final String judul;
  final List<String> catatan;
  final List<Widget> isi;

  const _KerangkaDialog({required this.judul, required this.catatan, required this.isi});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(judul, style: AppTextStyles.heading3Bold.copyWith(fontSize: 18))),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close_rounded, color: Colors.grey.shade600, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CatatanBackend(butir: catatan),
              const SizedBox(height: 16),
              for (final w in isi) ...[w, const SizedBox(height: 16)],
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                  const TombolHijau(label: 'Simpan', petunjuk: 'Menunggu backend'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _dropdown(String label, Map<int, String> pilihan) {
  return DropdownButtonFormField<int>(
    isExpanded: true,
    decoration: dekorInput(label, bantuan: pilihan.isEmpty ? 'Belum ada pilihan di server' : null),
    items: [for (final e in pilihan.entries) DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis))],
    onChanged: (_) {},
  );
}

/// Menghubungkan investor ke lahan dan mencatat nominal investasinya.
class FormAlokasiDialog extends StatelessWidget {
  final Map<int, String> investor;
  final Map<int, String> lahan;

  const FormAlokasiDialog({super.key, required this.investor, required this.lahan});

  @override
  Widget build(BuildContext context) {
    return _KerangkaDialog(
      judul: 'Tambah Alokasi Pendanaan',
      catatan: const [
        'Simpan belum aktif: butuh dua langkah tulis (hubungkan investor lewat PUT /lahan/:id lalu POST /investasi) dan data pelengkap (metode, bukti pembayaran, status) belum ada di formulir.',
        'Menunggu keputusan alur dari backend: sebaiknya satu endpoint khusus.',
      ],
      isi: [
        _dropdown('Investor', investor),
        _dropdown('Lahan', lahan),
        TextField(keyboardType: TextInputType.number, decoration: dekorInput('Nominal investasi (Rp)')),
      ],
    );
  }
}

/// Unggah PDF kontrak / MoU untuk sebuah investasi.
class FormDokumenDialog extends StatelessWidget {
  final List<AlokasiPendanaan> alokasi;

  const FormDokumenDialog({super.key, required this.alokasi});

  @override
  Widget build(BuildContext context) {
    final pilihan = {
      for (final a in alokasi) a.idInvestasi: '${a.namaInvestor} - ${a.namaLahan} (Rp. ${Lahan.ribuan(a.nominal)})',
    };

    return _KerangkaDialog(
      judul: 'Unggah Dokumen Legal',
      catatan: const [
        'Simpan belum aktif: POST /dokumenkontrak dibatasi sekitar 10 KB sehingga PDF ditolak.',
        'Pemilih file (file_picker) belum ditambahkan; menunggu batas ukuran diperbaiki.',
      ],
      isi: [
        _dropdown('Investasi (investor - lahan)', pilihan),
        TextField(decoration: dekorInput('Nomor kontrak')),
        TextField(decoration: dekorInput('Nama dokumen')),
        TextField(decoration: dekorInput('Tanggal mulai', bantuan: 'Format: 2026-12-31')),
        TextField(decoration: dekorInput('Tanggal selesai', bantuan: 'Format: 2026-12-31')),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: null,
            icon: const Icon(Icons.upload_file_outlined, size: 18),
            label: const Text('Pilih file PDF'),
          ),
        ),
      ],
    );
  }
}
