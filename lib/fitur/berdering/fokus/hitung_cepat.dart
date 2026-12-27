import 'dart:math';

import 'package:flutter/material.dart';

import '../../../bersama/kaca/kaca.dart';
import '../../../bersama/komponen/angka_cair.dart';
import '../../../bersama/teks.dart';
import '../../../bersama/tema.dart';
import 'soal.dart';

/// Satu soal hitungan dengan papan angka sendiri, supaya tombolnya besar.
class HitungCepat extends StatefulWidget {
  const HitungCepat({required this.saatSelesai, super.key});

  /// Benar bila jawabannya tepat.
  final ValueChanged<bool> saatSelesai;

  @override
  State<HitungCepat> createState() => _HitungCepatState();
}

class _HitungCepatState extends State<HitungCepat> {
  static const _angkaPaling = 3;
  static const _tinggiSoal = 76.0;
  static const _tinggiJawaban = 44.0;

  final _acak = Random();
  late Soal _soal = Soal.acak(_acak);
  String _jawaban = '';
  bool _salah = false;

  void _ketik(String angka) {
    if (_jawaban.length < _angkaPaling) setState(() => _jawaban += angka);
  }

  void _hapus() {
    if (_jawaban.isEmpty) return;
    setState(() => _jawaban = _jawaban.substring(0, _jawaban.length - 1));
  }

  void _kirim() {
    if (_jawaban.isEmpty) return;
    final benar = int.parse(_jawaban) == _soal.jawaban;
    widget.saatSelesai(benar);
    setState(() {
      _salah = !benar;
      _soal = Soal.acak(_acak);
      _jawaban = '';
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: _tinggiSoal,
        child: FittedBox(
          child: Row(
            spacing: Jarak.sedang,
            children: [
              AngkaCair('${_soal.kiri}', tinggi: _tinggiSoal),
              Text(
                _soal.operasi,
                style: Huruf.pernyataan.copyWith(fontSize: _tinggiSoal),
              ),
              AngkaCair('${_soal.kanan}', tinggi: _tinggiSoal),
            ],
          ),
        ),
      ),
      const SizedBox(height: Jarak.sedang),
      SizedBox(
        height: _tinggiJawaban,
        child: _jawaban.isEmpty
            ? Text(_salah ? Teks.salah : '?', style: Huruf.pernyataan)
            : AngkaCair(_jawaban, tinggi: _tinggiJawaban, tebal: 0.11),
      ),
      const SizedBox(height: Jarak.sedang),
      Expanded(child: _papan()),
    ],
  );

  Widget _papan() => Column(
    spacing: Jarak.kecil,
    children: [
      for (final baris in const ['123', '456', '789'])
        _baris([for (final angka in baris.split('')) _tombolAngka(angka)]),
      _baris([
        _tombol(
          const Icon(Icons.backspace_outlined, color: Warna.teks),
          _hapus,
          nama: Teks.hapusAngka,
        ),
        _tombolAngka('0'),
        _tombol(
          const Icon(Icons.check_rounded, color: Warna.diAtasAksen),
          _kirim,
          nama: Teks.kirimJawaban,
          isi: Warna.isiAksen,
        ),
      ]),
    ],
  );

  Widget _baris(List<Widget> tombol) => Expanded(
    child: Row(
      spacing: Jarak.kecil,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final satu in tombol) Expanded(child: satu)],
    ),
  );

  Widget _tombolAngka(String angka) =>
      _tombol(Text(angka, style: Huruf.pernyataan), () => _ketik(angka));

  Widget _tombol(
    Widget gambar,
    VoidCallback saatDiketuk, {
    String? nama,
    Color isi = Warna.isiKacaTahan,
  }) => Semantics(
    label: nama,
    child: Kaca(
      saatDiketuk: saatDiketuk,
      isi: isi,
      child: Center(child: gambar),
    ),
  );
}
