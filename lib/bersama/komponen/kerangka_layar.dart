import 'package:flutter/material.dart';

import '../teks.dart';
import '../tema.dart';
import 'daftar_memudar.dart';
import 'tombol_utama.dart';

/// Susunan layar isian: kepala, isi yang bisa digulir, dan satu tombol utama di bawah.
class KerangkaLayar extends StatelessWidget {
  const KerangkaLayar({
    required this.judul,
    required this.isi,
    required this.tombol,
    this.pendamping,
    super.key,
  });

  final String judul;
  final Widget isi;
  final TombolUtama tombol;

  /// Tindakan tambahan di ujung kanan kepala.
  final Widget? pendamping;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(Jarak.sedang),
            child: Row(
              spacing: Jarak.sedang,
              children: [
                TombolBundar(
                  ikon: Icons.arrow_back_rounded,
                  nama: Teks.kembali,
                  saatDitekan: () => Navigator.of(context).maybePop(),
                ),
                Expanded(child: Text(judul, style: Huruf.judul)),
                ?pendamping,
              ],
            ),
          ),
          Expanded(child: DaftarMemudar(child: isi)),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Jarak.tepi,
              vertical: Jarak.sedang,
            ),
            child: tombol,
          ),
        ],
      ),
    ),
  );
}
