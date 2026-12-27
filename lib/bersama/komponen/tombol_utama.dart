import 'package:flutter/material.dart';

import '../kaca/kaca.dart';
import '../tema.dart';

/// Tombol selebar layar. Bawaannya kaca berisi cahaya ufuk untuk tindakan utama.
class TombolUtama extends StatelessWidget {
  const TombolUtama({required this.teks, required this.saatDitekan, super.key})
    : _isi = Warna.isiAksen,
      _warnaTeks = Warna.diAtasAksen;

  /// Untuk pilihan kedua, supaya tidak bersaing dengan tindakan utama.
  const TombolUtama.redup({
    required this.teks,
    required this.saatDitekan,
    super.key,
  }) : _isi = Warna.isiKacaTahan,
       _warnaTeks = Warna.teks;

  final String teks;

  /// Kosong berarti tekanan diabaikan, misalnya saat sibuk.
  final VoidCallback? saatDitekan;
  final Color _isi;
  final Color _warnaTeks;

  @override
  Widget build(BuildContext context) => Kaca(
    saatDiketuk: saatDitekan,
    isi: _isi,
    sudut: Jarak.tinggiTombol / 2,
    child: SizedBox(
      height: Jarak.tinggiTombol,
      child: Center(
        child: Text(teks, style: Huruf.tombol.copyWith(color: _warnaTeks)),
      ),
    ),
  );
}

/// Tombol bundar untuk tindakan pendamping seperti kembali dan hapus.
class TombolBundar extends StatelessWidget {
  const TombolBundar({
    required this.ikon,
    required this.nama,
    required this.saatDitekan,
    super.key,
  });

  final IconData ikon;
  final String nama;
  final VoidCallback? saatDitekan;

  @override
  Widget build(BuildContext context) => Semantics(
    label: nama,
    child: Kaca(
      saatDiketuk: saatDitekan,
      sudut: Jarak.bidangSentuh / 2,
      child: SizedBox.square(
        dimension: Jarak.bidangSentuh,
        child: Icon(ikon, color: Warna.teks),
      ),
    ),
  );
}
