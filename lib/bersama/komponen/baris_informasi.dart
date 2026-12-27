import 'package:flutter/material.dart';

import '../tema.dart';

/// Judul dan keterangan dalam satu baris yang bisa diketuk, untuk diletakkan di dalam kaca.
class BarisInformasi extends StatelessWidget {
  const BarisInformasi({
    required this.judul,
    required this.saatDiketuk,
    this.keterangan,
    this.akhir,
    this.terpilih = false,
    super.key,
  });

  final String judul;
  final String? keterangan;
  final Widget? akhir;
  final bool terpilih;
  final VoidCallback saatDiketuk;

  @override
  Widget build(BuildContext context) {
    final keterangan = this.keterangan;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: terpilih,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: saatDiketuk,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: Jarak.bidangSentuh + Jarak.sedang,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Jarak.tepi,
                vertical: Jarak.sedang * 0.75,
              ),
              child: Row(
                spacing: Jarak.sedang,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: Durations.short4,
                          style: Huruf.judul.copyWith(
                            color: terpilih ? Warna.aksen : Warna.teks,
                          ),
                          child: Text(judul),
                        ),
                        if (keterangan != null)
                          Text(keterangan, style: Huruf.keterangan),
                      ],
                    ),
                  ),
                  ?akhir,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pemisah antarbaris di dalam satu kaca.
class GarisPemisah extends StatelessWidget {
  const GarisPemisah({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: Jarak.tepi),
    child: SizedBox(
      height: 1,
      width: double.infinity,
      child: ColoredBox(color: Warna.garisHalus),
    ),
  );
}
