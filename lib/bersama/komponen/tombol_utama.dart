import 'package:flutter/material.dart';

import '../kaca/kaca.dart';
import '../tema.dart';

/// Satu tindakan utama per layar, berupa kaca berisi cahaya ufuk.
class TombolUtama extends StatelessWidget {
  const TombolUtama({required this.teks, required this.saatDitekan, super.key});

  final String teks;

  /// Kosong berarti sedang sibuk dan tekanan diabaikan.
  final VoidCallback? saatDitekan;

  @override
  Widget build(BuildContext context) => Kaca(
    saatDiketuk: saatDitekan,
    isi: Warna.isiAksen,
    sudut: Jarak.tinggiTombol / 2,
    child: SizedBox(
      height: Jarak.tinggiTombol,
      child: Center(
        child: Text(
          teks,
          style: Huruf.tombol.copyWith(color: Warna.diAtasAksen),
        ),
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
        child: Icon(ikon, color: Warna.teks, size: 24),
      ),
    ),
  );
}
