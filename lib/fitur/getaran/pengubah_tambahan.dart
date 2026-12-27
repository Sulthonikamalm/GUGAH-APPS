import 'dart:math';

import 'package:flutter/material.dart';

import '../../bersama/komponen/pengatur_tingkat.dart';
import '../../bersama/komponen/tanya.dart';
import '../../bersama/komponen/tombol_utama.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';

const langkahMulaiMs = 100;

/// Mengubah satu getaran tambahan. Setiap geseran langsung dikirim ke [saatBerubah].
Future<void> bukaPengubahTambahan(
  BuildContext context, {
  required TambahanGetar awal,
  required int putaranMs,
  required ValueChanged<TambahanGetar> saatBerubah,
  required VoidCallback saatDihapus,
}) => bukaPanel<void>(
  context,
  () => _PengubahTambahan(
    awal: awal,
    putaranMs: putaranMs,
    saatBerubah: saatBerubah,
    saatDihapus: saatDihapus,
  ),
);

class _PengubahTambahan extends StatefulWidget {
  const _PengubahTambahan({
    required this.awal,
    required this.putaranMs,
    required this.saatBerubah,
    required this.saatDihapus,
  });

  final TambahanGetar awal;
  final int putaranMs;
  final ValueChanged<TambahanGetar> saatBerubah;
  final VoidCallback saatDihapus;

  @override
  State<_PengubahTambahan> createState() => _PengubahTambahanState();
}

class _PengubahTambahanState extends State<_PengubahTambahan> {
  static const _lamaMs = (paling: 1000, langkah: 50);
  static const _kekuatan = (paling: 255, langkah: 17);
  static const _ulangMs = (paling: 5000, langkah: 200);

  // Letaknya bisa melewati ujung nada bila pemilik berganti ke nada yang lebih pendek.
  late int _mulai = min(widget.awal.mulaiMs, widget.putaranMs - langkahMulaiMs);
  late int _lama = widget.awal.durasiMs;
  late int _tenaga = widget.awal.kekuatan;
  late int? _ulang = widget.awal.ulangTiapMs;

  static int _lamaDari(int tingkat) => (tingkat + 1) * _lamaMs.langkah;

  static int _tenagaDari(int tingkat) => (tingkat + 1) * _kekuatan.langkah;

  static int? _ulangDari(int tingkat) =>
      tingkat == 0 ? null : tingkat * _ulangMs.langkah;

  void _ganti(VoidCallback perubahan) {
    setState(perubahan);
    widget.saatBerubah(
      TambahanGetar(
        mulaiMs: _mulai,
        durasiMs: _lama,
        kekuatan: _tenaga,
        ulangTiapMs: _ulang,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PengaturTingkat(
          judul: Teks.mulaiPada,
          teks: (tingkat) => Teks.detik(tingkat * langkahMulaiMs),
          nilai: _mulai ~/ langkahMulaiMs,
          paling: widget.putaranMs ~/ langkahMulaiMs - 1,
          saatBerubah: (baru) => _ganti(() => _mulai = baru * langkahMulaiMs),
        ),
        PengaturTingkat(
          judul: Teks.lamaGetar,
          teks: (tingkat) => Teks.detik(_lamaDari(tingkat)),
          nilai: _lama ~/ _lamaMs.langkah - 1,
          paling: _lamaMs.paling ~/ _lamaMs.langkah - 1,
          saatBerubah: (baru) => _ganti(() => _lama = _lamaDari(baru)),
        ),
        PengaturTingkat(
          judul: Teks.kekuatan,
          teks: (tingkat) =>
              Teks.persen(_tenagaDari(tingkat) / _kekuatan.paling),
          nilai: _tenaga ~/ _kekuatan.langkah - 1,
          paling: _kekuatan.paling ~/ _kekuatan.langkah - 1,
          saatBerubah: (baru) => _ganti(() => _tenaga = _tenagaDari(baru)),
        ),
        PengaturTingkat(
          judul: Teks.ulang,
          teks: (tingkat) => Teks.ulangTiap(_ulangDari(tingkat)),
          nilai: (_ulang ?? 0) ~/ _ulangMs.langkah,
          paling: _ulangMs.paling ~/ _ulangMs.langkah,
          saatBerubah: (baru) => _ganti(() => _ulang = _ulangDari(baru)),
        ),
        const SizedBox(height: Jarak.sedang),
        TombolUtama(
          teks: Teks.selesai,
          saatDitekan: () => Navigator.of(context).pop(),
        ),
        const SizedBox(height: Jarak.sedang),
        TombolUtama(
          teks: Teks.hapus,
          isi: Warna.isiKacaTahan,
          warnaTeks: Warna.teks,
          saatDitekan: () {
            widget.saatDihapus();
            Navigator.of(context).pop();
          },
        ),
      ],
    ),
  );
}
