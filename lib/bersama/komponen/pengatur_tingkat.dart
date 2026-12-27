import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema.dart';

/// Penggeser bertahap berisi cairan. Dipakai untuk semua nilai yang punya tingkatan.
class PengaturTingkat extends StatelessWidget {
  const PengaturTingkat({
    required this.judul,
    required this.teks,
    required this.nilai,
    required this.paling,
    required this.saatBerubah,
    super.key,
  });

  final String judul;

  /// Tulisan untuk tingkat tertentu, juga dibacakan oleh pembaca layar.
  final String Function(int tingkat) teks;

  /// Tingkat ke berapa, mulai dari 0 sampai [paling].
  final int nilai;
  final int paling;
  final ValueChanged<int> saatBerubah;

  void _pindah(int baru) {
    final sah = baru.clamp(0, paling);
    if (sah == nilai) return;
    HapticFeedback.selectionClick();
    saatBerubah(sah);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    slider: true,
    label: judul,
    value: teks(nilai),
    increasedValue: teks(min(nilai + 1, paling)),
    decreasedValue: teks(max(nilai - 1, 0)),
    onIncrease: () => _pindah(nilai + 1),
    onDecrease: () => _pindah(nilai - 1),
    excludeSemantics: true,
    child: Column(
      children: [
        Row(
          spacing: Jarak.sedang,
          children: [
            Expanded(child: Text(judul, style: Huruf.judul)),
            Text(teks(nilai), style: Huruf.judul.copyWith(color: Warna.aksen)),
          ],
        ),
        LayoutBuilder(
          builder: (context, batas) {
            void ikuti(Offset letak) => _pindah(
              ((letak.dx - _PelukisTingkat.jari) /
                      (batas.maxWidth - _PelukisTingkat.jari * 2) *
                      paling)
                  .round(),
            );
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (sentuhan) => ikuti(sentuhan.localPosition),
              onHorizontalDragUpdate: (geser) => ikuti(geser.localPosition),
              child: SizedBox(
                height: Jarak.bidangSentuh,
                width: double.infinity,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: nilai / paling),
                  duration: Durations.medium2,
                  curve: Curves.easeOutBack,
                  builder: (context, letak, _) =>
                      CustomPaint(painter: _PelukisTingkat(letak)),
                ),
              ),
            );
          },
        ),
      ],
    ),
  );
}

class _PelukisTingkat extends CustomPainter {
  const _PelukisTingkat(this.letak);

  static const jari = 15.0;
  static const _tebal = 10.0;

  final double letak;

  @override
  void paint(Canvas kanvas, Size ukuran) {
    final tengah = ukuran.height / 2;
    final titik = jari + (ukuran.width - jari * 2) * letak;
    RRect jalur(double sampai) => RRect.fromLTRBR(
      0,
      tengah - _tebal / 2,
      sampai,
      tengah + _tebal / 2,
      const Radius.circular(_tebal / 2),
    );
    final cairan = Paint()
      ..shader = Warna.cairanAksen.createShader(
        Rect.fromLTWH(0, tengah - jari, ukuran.width, jari * 2),
      );
    kanvas
      ..drawRRect(jalur(ukuran.width), Paint()..color = Warna.jalurSakelar)
      ..drawRRect(jalur(titik), cairan)
      ..drawCircle(
        Offset(titik, tengah + 4),
        jari,
        Paint()
          ..color = Warna.bayangan
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      )
      ..drawCircle(Offset(titik, tengah), jari, cairan)
      ..drawCircle(
        Offset(titik, tengah),
        jari - 0.6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Warna.kilapAngka,
      );
  }

  @override
  bool shouldRepaint(_PelukisTingkat lama) => letak != lama.letak;
}
