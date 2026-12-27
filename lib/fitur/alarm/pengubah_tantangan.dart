import 'package:flutter/material.dart';

import '../../bersama/komponen/pengatur_tingkat.dart';
import '../../bersama/komponen/tanya.dart';
import '../../bersama/komponen/tombol_utama.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';

/// Tantangan hanya bisa diperberat, tidak bisa lebih ringan dari bawaan.
Future<void> bukaPengubahTantangan(
  BuildContext context, {
  required Alarm awal,
  required void Function(int goyangan, int langkah) saatBerubah,
}) => bukaPanel<void>(
  context,
  () => _PengubahTantangan(awal: awal, saatBerubah: saatBerubah),
);

class _PengubahTantangan extends StatefulWidget {
  const _PengubahTantangan({required this.awal, required this.saatBerubah});

  final Alarm awal;
  final void Function(int goyangan, int langkah) saatBerubah;

  @override
  State<_PengubahTantangan> createState() => _PengubahTantanganState();
}

class _PengubahTantanganState extends State<_PengubahTantangan> {
  static const _goyanganPaling = 60;
  static const _langkahPaling = 100;
  static const _selangGoyangan = 5;
  static const _selangLangkah = 10;

  late int _goyangan = widget.awal.targetGoyangan;
  late int _langkah = widget.awal.targetLangkah;

  static int _goyanganDari(int tingkat) =>
      targetGoyanganBawaan + tingkat * _selangGoyangan;

  static int _langkahDari(int tingkat) =>
      targetLangkahBawaan + tingkat * _selangLangkah;

  void _ganti(VoidCallback perubahan) {
    setState(perubahan);
    widget.saatBerubah(_goyangan, _langkah);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(Teks.penjelasanTantangan, style: Huruf.keterangan),
      const SizedBox(height: Jarak.sedang),
      PengaturTingkat(
        judul: Teks.goyangkan,
        teks: (tingkat) => Teks.kali(_goyanganDari(tingkat)),
        nilai: (_goyangan - targetGoyanganBawaan) ~/ _selangGoyangan,
        paling: (_goyanganPaling - targetGoyanganBawaan) ~/ _selangGoyangan,
        saatBerubah: (baru) => _ganti(() => _goyangan = _goyanganDari(baru)),
      ),
      PengaturTingkat(
        judul: Teks.berjalan,
        teks: (tingkat) => Teks.langkah(_langkahDari(tingkat)),
        nilai: (_langkah - targetLangkahBawaan) ~/ _selangLangkah,
        paling: (_langkahPaling - targetLangkahBawaan) ~/ _selangLangkah,
        saatBerubah: (baru) => _ganti(() => _langkah = _langkahDari(baru)),
      ),
      const SizedBox(height: Jarak.sedang),
      TombolUtama(
        teks: Teks.selesai,
        saatDitekan: () => Navigator.of(context).pop(),
      ),
    ],
  );
}
