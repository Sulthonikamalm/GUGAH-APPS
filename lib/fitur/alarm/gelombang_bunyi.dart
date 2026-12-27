import 'dart:math';

import 'package:flutter/material.dart';

import '../../bersama/tema.dart';

/// Batang yang naik turun selama nada dicoba.
class GelombangBunyi extends StatefulWidget {
  const GelombangBunyi({super.key});

  @override
  State<GelombangBunyi> createState() => _GelombangBunyiState();
}

class _GelombangBunyiState extends State<GelombangBunyi>
    with SingleTickerProviderStateMixin {
  late final _ayun = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _ayun.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(28, 24), painter: _PelukisGelombang(_ayun));
}

class _PelukisGelombang extends CustomPainter {
  _PelukisGelombang(this._ayun) : super(repaint: _ayun);

  static const _jumlah = 4;

  final Animation<double> _ayun;

  @override
  void paint(Canvas kanvas, Size ukuran) {
    final cat = Paint()
      ..color = Warna.aksen
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.5;
    final jarak = ukuran.width / _jumlah;
    for (var urutan = 0; urutan < _jumlah; urutan++) {
      final putaran = _ayun.value * (urutan.isEven ? 1 : 2) + urutan * 0.27;
      final tinggi = ukuran.height * (0.25 + 0.6 * pow(sin(putaran * pi), 2));
      final x = jarak * (urutan + 0.5);
      kanvas.drawLine(
        Offset(x, (ukuran.height - tinggi) / 2),
        Offset(x, (ukuran.height + tinggi) / 2),
        cat,
      );
    }
  }

  @override
  bool shouldRepaint(_PelukisGelombang lama) => false;
}
