import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema.dart';

/// Sakelar dengan tetesan yang memanjang saat mengalir ke sisi lain.
class SakelarCair extends StatelessWidget {
  const SakelarCair({
    required this.nyala,
    required this.nama,
    required this.saatBerubah,
    super.key,
  });

  static const _ukuran = Size(64, 38);

  final bool nyala;
  final String nama;
  final ValueChanged<bool> saatBerubah;

  @override
  Widget build(BuildContext context) => Semantics(
    label: nama,
    toggled: nyala,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.lightImpact();
        saatBerubah(!nyala);
      },
      child: SizedBox(
        width: _ukuran.width + Jarak.kecil,
        height: Jarak.bidangSentuh,
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: nyala ? 1 : 0),
            duration: Durations.medium3,
            curve: Curves.easeInOutCubic,
            builder: (context, letak, _) =>
                CustomPaint(size: _ukuran, painter: _PelukisSakelar(letak)),
          ),
        ),
      ),
    ),
  );
}

class _PelukisSakelar extends CustomPainter {
  const _PelukisSakelar(this.letak);

  static const _sela = 5.0;

  final double letak;

  @override
  void paint(Canvas kanvas, Size ukuran) {
    final jalur = RRect.fromRectAndRadius(
      Offset.zero & ukuran,
      Radius.circular(ukuran.height / 2),
    );
    kanvas
      ..drawRRect(jalur, Paint()..color = Warna.jalurSakelar)
      ..drawRRect(
        jalur,
        Paint()
          ..shader = Warna.cairanAksen.createShader(Offset.zero & ukuran)
          ..color = Colors.black.withValues(alpha: letak),
      )
      ..drawRRect(
        jalur.deflate(0.6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Color.lerp(Warna.tepiSakelar, Warna.kilapAngka, letak)!,
      );

    final garisTengah = ukuran.height - _sela * 2;
    final regang = sin(pi * letak);
    final lebar = garisTengah + regang * garisTengah * 0.55;
    final tinggi = garisTengah - regang * garisTengah * 0.22;
    final kiri = _sela + (ukuran.width - _sela * 2 - lebar) * letak;
    kanvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(kiri, (ukuran.height - tinggi) / 2, lebar, tinggi),
        Radius.circular(tinggi / 2),
      ),
      Paint()..color = Color.lerp(Warna.teksRedup, Warna.diAtasAksen, letak)!,
    );
  }

  @override
  bool shouldRepaint(_PelukisSakelar lama) => letak != lama.letak;
}
