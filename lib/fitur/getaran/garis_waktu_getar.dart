import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../bersama/tema.dart';
import '../../jembatan/model.dart';

/// Hentakan sepanjang satu putaran nada. Selama dicoba, penandanya bergerak bersama suara.
class GarisWaktuGetar extends StatefulWidget {
  const GarisWaktuGetar({
    required this.hentakan,
    required this.tambahan,
    required this.putaranMs,
    required this.berbunyi,
    required this.saatDiketuk,
    super.key,
  });

  final List<Hentakan> hentakan;
  final List<TambahanGetar> tambahan;
  final int putaranMs;
  final bool berbunyi;

  /// Diberi letak ketukan dalam milidetik.
  final ValueChanged<int> saatDiketuk;

  @override
  State<GarisWaktuGetar> createState() => _GarisWaktuGetarState();
}

class _GarisWaktuGetarState extends State<GarisWaktuGetar>
    with SingleTickerProviderStateMixin {
  static const _tinggi = 148.0;
  static const _lebarPerDetik = 40.0;

  final _penggulir = ScrollController();
  final _posisiMs = ValueNotifier<double>(0);
  late final Ticker _detak;

  @override
  void initState() {
    super.initState();
    _detak = createTicker(_maju);
    if (widget.berbunyi) _detak.start();
  }

  @override
  void didUpdateWidget(GarisWaktuGetar lama) {
    super.didUpdateWidget(lama);
    if (widget.berbunyi == lama.berbunyi) return;
    if (widget.berbunyi) {
      _detak.start();
    } else {
      _detak.stop();
      _posisiMs.value = 0;
    }
  }

  @override
  void dispose() {
    _detak.dispose();
    _posisiMs.dispose();
    _penggulir.dispose();
    super.dispose();
  }

  void _maju(Duration berlalu) {
    _posisiMs.value = berlalu.inMilliseconds % widget.putaranMs.toDouble();
    if (!_penggulir.hasClients) return;
    // Lagu panjang digulir supaya penandanya tetap di tengah.
    final letak = _penggulir.position;
    final lebar = letak.maxScrollExtent + letak.viewportDimension;
    _penggulir.jumpTo(
      (_posisiMs.value / widget.putaranMs * lebar - letak.viewportDimension / 2)
          .clamp(0.0, letak.maxScrollExtent),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, batas) {
      final lebar = max(
        batas.maxWidth,
        widget.putaranMs / Duration.millisecondsPerSecond * _lebarPerDetik,
      );
      return SingleChildScrollView(
        controller: _penggulir,
        scrollDirection: Axis.horizontal,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (sentuhan) => widget.saatDiketuk(
            (sentuhan.localPosition.dx / lebar * widget.putaranMs).round(),
          ),
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size(lebar, _tinggi),
              painter: _PelukisGarisWaktu(widget, _posisiMs),
            ),
          ),
        ),
      );
    },
  );
}

class _PelukisGarisWaktu extends CustomPainter {
  _PelukisGarisWaktu(this._isi, this._posisiMs) : super(repaint: _posisiMs);

  static const _ruangAtas = 18.0;
  static const _ruangBawah = 24.0;
  static const _lebarMinimal = 3.0;

  final GarisWaktuGetar _isi;
  final ValueNotifier<double> _posisiMs;

  @override
  void paint(Canvas kanvas, Size ukuran) {
    final perMs = ukuran.width / _isi.putaranMs;
    final tinggiPenuh = ukuran.height - _ruangAtas - _ruangBawah;
    final tengah = _ruangAtas + tinggiPenuh / 2;
    final terlihat = kanvas.getLocalClipBounds();
    final biasa = Paint()
      ..shader = Warna.cairanAksen.createShader(
        Rect.fromLTWH(0, _ruangAtas, ukuran.width, tinggiPenuh),
      );
    final menyala = Paint()..color = Warna.teks;

    for (final satu in _isi.hentakan) {
      final kiri = satu.mulaiMs * perMs;
      final lebar = max(_lebarMinimal, satu.durasiMs * perMs - 1.5);
      if (kiri + lebar < terlihat.left || kiri > terlihat.right) continue;
      final tinggi = tinggiPenuh * satu.kekuatan / 255;
      final dilewati =
          _isi.berbunyi &&
          _posisiMs.value >= satu.mulaiMs &&
          _posisiMs.value < satu.mulaiMs + satu.durasiMs;
      kanvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(kiri, tengah - tinggi / 2, lebar, tinggi),
          Radius.circular(min(lebar / 2, 9)),
        ),
        dilewati ? menyala : biasa,
      );
    }
    for (final satu in _isi.tambahan) {
      kanvas.drawCircle(
        Offset(satu.mulaiMs * perMs + 4, _ruangAtas / 2),
        4,
        menyala,
      );
    }
    _lukisDetik(kanvas, ukuran, terlihat);
    if (_isi.berbunyi) {
      final x = _posisiMs.value * perMs;
      kanvas.drawLine(
        Offset(x, _ruangAtas - 6),
        Offset(x, ukuran.height - _ruangBawah + 6),
        Paint()
          ..color = Warna.teks
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _lukisDetik(Canvas kanvas, Size ukuran, Rect terlihat) {
    const selang = 2;
    final perDetik =
        ukuran.width * Duration.millisecondsPerSecond / _isi.putaranMs;
    for (var detik = 0; detik * perDetik < ukuran.width; detik += selang) {
      final x = detik * perDetik;
      if (x < terlihat.left - perDetik || x > terlihat.right) continue;
      final angka = TextPainter(
        text: TextSpan(text: '$detik', style: Huruf.keterangan),
        textDirection: TextDirection.ltr,
      )..layout();
      angka
        ..paint(kanvas, Offset(x, ukuran.height - angka.height))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_PelukisGarisWaktu lama) => _isi != lama._isi;
}
