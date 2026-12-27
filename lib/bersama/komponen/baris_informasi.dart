import 'package:flutter/material.dart';

import '../tema.dart';

/// Ikon, judul, dan keterangan dalam satu baris yang bisa diketuk.
class BarisInformasi extends StatelessWidget {
  const BarisInformasi({
    required this.ikon,
    required this.judul,
    this.keterangan,
    this.ikonAkhir,
    this.terpilih = false,
    this.saatDiketuk,
    super.key,
  });

  final IconData ikon;
  final String judul;
  final String? keterangan;
  final IconData? ikonAkhir;
  final bool terpilih;
  final VoidCallback? saatDiketuk;

  @override
  Widget build(BuildContext context) {
    final keterangan = this.keterangan;
    return Material(
      color: terpilih ? Warna.kartuTerang : Warna.kartu,
      borderRadius: BorderRadius.circular(Jarak.lengkung),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: saatDiketuk,
        selected: terpilih,
        minTileHeight: Jarak.bidangSentuh + Jarak.kecil,
        contentPadding: const EdgeInsets.symmetric(horizontal: Jarak.sedang),
        leading: Icon(ikon, color: Warna.aksen),
        title: Text(judul, style: Huruf.isi),
        subtitle: keterangan == null
            ? null
            : Text(keterangan, style: Huruf.keterangan),
        trailing: ikonAkhir == null
            ? null
            : Icon(ikonAkhir, color: terpilih ? Warna.aksen : Warna.teksRedup),
      ),
    );
  }
}
