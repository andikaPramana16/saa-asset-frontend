import 'package:flutter/material.dart';
import 'package:saa_asset_management_frontend/core/theme.dart';
import 'package:saa_asset_management_frontend/services/admin_lahan_service.dart';
import 'package:saa_asset_management_frontend/widgets/admin_ui.dart';

/// Formulir registrasi lahan baru (atau detail lahan kalau [ubah] diisi).
/// Tombol Simpan belum aktif: lihat catatan di bagian atas formulir.
class FormLahanView extends StatefulWidget {
  final PilihanFormLahan pilihan;
  final LahanAdmin? ubah;
  final VoidCallback onKembali;

  const FormLahanView({super.key, required this.pilihan, this.ubah, required this.onKembali});

  @override
  State<FormLahanView> createState() => _FormLahanViewState();
}

class _FormLahanViewState extends State<FormLahanView> {
  late final TextEditingController _nama;
  late final TextEditingController _alamat;
  late final TextEditingController _koordinat;
  late final TextEditingController _luas;
  late final TextEditingController _nilai;
  late final TextEditingController _deskripsi;

  int? _idPenanggungJawab;
  int? _idListrik;
  int? _idAir;
  int? _idJalan;
  int? _idSinyal;

  @override
  void initState() {
    super.initState();
    final l = widget.ubah?.lahan;
    _nama = TextEditingController(text: l?.namaLahan ?? '');
    _alamat = TextEditingController(text: l?.alamat ?? '');
    _koordinat = TextEditingController(text: l?.koordinat ?? '');
    _luas = TextEditingController(text: l == null ? '' : l.luasLahan.toString());
    _nilai = TextEditingController(text: l == null ? '' : l.nilaiLahan.round().toString());
    _deskripsi = TextEditingController(text: l?.deskripsi ?? '');
    _idPenanggungJawab = widget.pilihan.penanggungJawab.containsKey(l?.idPenanggungJawab) ? l?.idPenanggungJawab : null;
  }

  @override
  void dispose() {
    for (final c in [_nama, _alamat, _koordinat, _luas, _nilai, _deskripsi]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _dropdown(String label, Map<int, String> pilihan, int? nilai, ValueChanged<int?> onChanged, {String? bantuan}) {
    return DropdownButtonFormField<int>(
      initialValue: nilai,
      isExpanded: true,
      decoration: dekorInput(label, bantuan: pilihan.isEmpty ? 'Belum ada pilihan di server' : bantuan),
      items: [for (final e in pilihan.entries) DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis))],
      onChanged: onChanged,
    );
  }

  Widget _uploadNonaktif(String label, String keterangan) {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.upload_file_outlined, size: 18),
          label: Text(label),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(keterangan, style: AppTextStyles.body.copyWith(fontSize: 12, color: Colors.grey.shade600))),
      ],
    );
  }

  /// Dua kolom kalau layar lebar, satu kolom kalau sempit.
  Widget _baris(List<Widget> anak) {
    return LayoutBuilder(builder: (context, c) {
      final dua = c.maxWidth > 700;
      final lebar = dua ? (c.maxWidth - 16) / 2 : c.maxWidth;
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [for (final a in anak) SizedBox(width: lebar, child: a)],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pilihan;
    final ubah = widget.ubah != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: widget.onKembali,
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('Kembali ke daftar lahan'),
          ),
          const SizedBox(height: 8),

          const CatatanBackend(butir: [
            'Simpan belum aktif: POST /lahan mewajibkan IdInvestor valid, padahal investor dihubungkan di Manajemen Kemitraan.',
            'Belum ada kolom dan unggah foto lahan, serta unggah dokumen sertifikat (sekarang hanya teks).',
            'IdAdmin dan CreateBy menunggu login. Daftar pilihan infrastruktur di server masih data uji.',
          ]),
          const SizedBox(height: 16),

          KartuPutih(
            judul: 'Data Lahan',
            child: _baris([
              TextField(controller: _nama, readOnly: ubah, decoration: dekorInput('Nama lahan')),
              TextField(controller: _alamat, readOnly: ubah, decoration: dekorInput('Alamat lengkap')),
              TextField(
                controller: _koordinat,
                readOnly: ubah,
                decoration: dekorInput('Koordinat', bantuan: 'Contoh: -7.3305,112.7681'),
              ),
              TextField(
                controller: _luas,
                readOnly: ubah,
                keyboardType: TextInputType.number,
                decoration: dekorInput('Luas lahan (m²)'),
              ),
              TextField(
                controller: _nilai,
                readOnly: ubah,
                keyboardType: TextInputType.number,
                decoration: dekorInput('Estimasi / nilai lahan (Rp)'),
              ),
              _dropdown(
                'Alokasi penanggung jawab',
                p.penanggungJawab,
                _idPenanggungJawab,
                ubah ? (_) {} : (v) => setState(() => _idPenanggungJawab = v),
                bantuan: 'Hanya pengguna aktif.',
              ),
            ]),
          ),
          const SizedBox(height: 16),

          KartuPutih(
            judul: 'Dokumen dan Foto',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _uploadNonaktif('Unggah dokumen sertifikat', 'Belum tersedia (menunggu backend).'),
                const SizedBox(height: 12),
                _uploadNonaktif('Unggah foto / visual lahan', 'Belum tersedia (menunggu backend).'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          KartuPutih(
            judul: 'Infrastruktur dan Fasilitas',
            child: _baris([
              _dropdown('Akses listrik', p.aksesListrik, _idListrik, (v) => setState(() => _idListrik = v)),
              _dropdown('Sumber air irigasi', p.sumberAir, _idAir, (v) => setState(() => _idAir = v)),
              _dropdown('Akses jalan logistik', p.aksesJalan, _idJalan, (v) => setState(() => _idJalan = v)),
              _dropdown('Kualitas sinyal seluler / internet', p.kualitasSinyal, _idSinyal, (v) => setState(() => _idSinyal = v)),
            ]),
          ),
          const SizedBox(height: 16),

          KartuPutih(
            judul: 'Deskripsi',
            child: TextField(
              controller: _deskripsi,
              readOnly: ubah,
              maxLines: 4,
              decoration: dekorInput('Deskripsi lahan'),
            ),
          ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: widget.onKembali, child: Text(ubah ? 'Tutup' : 'Batal')),
              const SizedBox(width: 12),
              const TombolHijau(label: 'Simpan', petunjuk: 'Menunggu backend dan login'),
            ],
          ),
        ],
      ),
    );
  }
}
