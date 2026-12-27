import 'package:flutter/material.dart';

import '../../bersama/komponen/pengatur_tingkat.dart';
import '../../bersama/komponen/sakelar_cair.dart';
import '../../bersama/komponen/tanya.dart';
import '../../bersama/komponen/tombol_utama.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';

typedef Tantangan = Map<Tahap, int>;

/// Memilih tantangan dan targetnya. Targetnya tidak bisa lebih ringan dari bawaan.
Future<void> bukaPengubahTantangan(
  BuildContext context, {
  required Tantangan awal,
  required ValueChanged<Tantangan> saatBerubah,
}) => bukaPanel<void>(
  context,
  () => _PengubahTantangan(awal: awal, saatBerubah: saatBerubah),
);

class _PengubahTantangan extends StatefulWidget {
  const _PengubahTantangan({required this.awal, required this.saatBerubah});

  final Tantangan awal;
  final ValueChanged<Tantangan> saatBerubah;

  @override
  State<_PengubahTantangan> createState() => _PengubahTantanganState();
}

class _PengubahTantanganState extends State<_PengubahTantangan> {
  static const _batas = {
    Tahap.goyang: (ringan: 20, berat: 60, selang: 5),
    Tahap.hitung: (ringan: 5, berat: 15, selang: 1),
    Tahap.bola: (ringan: 10, berat: 30, selang: 5),
    Tahap.langkah: (ringan: 30, berat: 100, selang: 10),
  };

  late Tantangan _terpilih = widget.awal;

  void _ganti(Tantangan baru) {
    setState(() => _terpilih = baru);
    widget.saatBerubah(baru);
  }

  void _pilih(Tahap tahap, bool nyala) {
    if (nyala) {
      _ganti({..._terpilih, tahap: _batas[tahap]!.ringan});
    } else if (_terpilih.length > 1) {
      // Alarm tanpa tantangan sama saja dengan alarm biasa, jadi yang terakhir tetap menyala.
      _ganti({..._terpilih}..remove(tahap));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Jarak.sedang,
    children: [
      const Text(Teks.penjelasanTantangan, style: Huruf.keterangan),
      Flexible(
        child: SingleChildScrollView(
          child: Column(
            children: [for (final satu in Tahap.tantangan) _baris(satu)],
          ),
        ),
      ),
      if (_terpilih.keys.any((satu) => satu.diLayar))
        const Text(Teks.penjelasanFokus, style: Huruf.keterangan),
      TombolUtama(
        teks: Teks.selesai,
        saatDitekan: () => Navigator.of(context).pop(),
      ),
    ],
  );

  Widget _baris(Tahap tahap) {
    final nama = Teks.namaTantangan(tahap);
    final target = _terpilih[tahap];
    final (:ringan, :berat, :selang) = _batas[tahap]!;
    return Row(
      spacing: Jarak.sedang,
      children: [
        Expanded(
          child: target == null
              ? Text(nama, style: Huruf.judul)
              : PengaturTingkat(
                  judul: nama,
                  teks: (tingkat) =>
                      Teks.jumlahTantangan(tahap, ringan + tingkat * selang),
                  nilai: (target - ringan) ~/ selang,
                  paling: (berat - ringan) ~/ selang,
                  saatBerubah: (tingkat) =>
                      _ganti({..._terpilih, tahap: ringan + tingkat * selang}),
                ),
        ),
        SakelarCair(
          nyala: target != null,
          nama: nama,
          saatBerubah: (nyala) => _pilih(tahap, nyala),
        ),
      ],
    );
  }
}
