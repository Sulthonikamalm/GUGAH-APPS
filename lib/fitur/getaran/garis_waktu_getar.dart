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
      // Selama dicoba, hanya penandanya yang dilukis ulang. Polanya tersimpan di lapisan sendiri.
      return RepaintBoundary(
        child: SingleChildScrollView(
          controller: _penggulir,
          scrollDirection: Axis.horizontal,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (sentuhan) => widget.saatDiketuk(
              (sentuhan.localPosition.dx / lebar * widget.putaranMs).round(),
            ),
            child: CustomPaint(
              foregroundPainter: widget.berbunyi
                  ? _PelukisPenanda(widget, _posisiMs)
                  : null,
              child: RepaintBoundary(
                child: CustomPaint(
                  size: Size(lebar, _tinggi),
                  painter: _PelukisPola(widget),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Letak bersama milik pelukis pola dan pelukis penanda.
abstract class _PelukisGaris extends CustomPainter {
  const _PelukisGaris(this.isi, {super.repaint});

  static const ruangAtas = 18.0;
  static const ruangBawah = 24.0;
  static const _lebarMinimal = 3.0;

  final GarisWaktuGetar isi;

  void lukisHentakan(Canvas kanvas, Size ukuran, Hentakan satu, Paint cat) {
    final perMs = ukuran.width / isi.putaranMs;
    final tinggiPenuh = ukuran.height - ruangAtas - ruangBawah;
    final lebar = max(_lebarMinimal, satu.durasiMs * perMs - 1.5);
    final tinggi = tinggiPenuh * satu.kekuatan / 255;
    kanvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          satu.mulaiMs * perMs,
          ruangAtas + (tinggiPenuh - tinggi) / 2,
          lebar,
          tinggi,
        ),
        Radius.circular(min(lebar / 2, 9)),
      ),
      cat,
    );
  }
}

class _PelukisPola extends _PelukisGaris {
  const _PelukisPola(super.isi);

  @override
  void paint(Canvas kanvas, Size ukuran) {
    final perMs = ukuran.width / isi.putaranMs;
    final cairan = Paint()
      ..shader = Warna.cairanAksen.createShader(
        Rect.fromLTRB(
          0,
          _PelukisGaris.ruangAtas,
          ukuran.width,
          ukuran.height - _PelukisGaris.ruangBawah,
        ),
      );
    for (final satu in isi.hentakan) {
      lukisHentakan(kanvas, ukuran, satu, cairan);
    }
    final titik = Paint()..color = Warna.teks;
    for (final satu in isi.tambahan) {
      kanvas.drawCircle(
        Offset(satu.mulaiMs * perMs + 4, _PelukisGaris.ruangAtas / 2),
        4,
        titik,
      );
    }
    _lukisDetik(kanvas, ukuran, perMs * Duration.millisecondsPerSecond);
  }

  void _lukisDetik(Canvas kanvas, Size ukuran, double perDetik) {
    const selang = 2;
    for (var detik = 0; detik * perDetik < ukuran.width; detik += selang) {
      final angka = TextPainter(
        text: TextSpan(text: '$detik', style: Huruf.keterangan),
        textDirection: TextDirection.ltr,
      )..layout();
      angka
        ..paint(kanvas, Offset(detik * perDetik, ukuran.height - angka.height))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_PelukisPola lama) =>
      isi.hentakan != lama.isi.hentakan ||
      isi.tambahan != lama.isi.tambahan ||
      isi.putaranMs != lama.isi.putaranMs;
}

/// Garis posisi suara, dan hentakan yang sedang terasa.
class _PelukisPenanda extends _PelukisGaris {
  const _PelukisPenanda(super.isi, this._posisiMs) : super(repaint: _posisiMs);

  final ValueNotifier<double> _posisiMs;

  @override
  void paint(Canvas kanvas, Size ukuran) {
    final cat = Paint()
      ..color = Warna.teks
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final posisi = _posisiMs.value;
    for (final satu in isi.hentakan) {
      if (posisi >= satu.mulaiMs && posisi < satu.mulaiMs + satu.durasiMs) {
        lukisHentakan(kanvas, ukuran, satu, cat);
      }
    }
    final x = posisi * ukuran.width / isi.putaranMs;
    kanvas.drawLine(
      Offset(x, _PelukisGaris.ruangAtas - 6),
      Offset(x, ukuran.height - _PelukisGaris.ruangBawah + 6),
      cat,
    );
  }

  @override
  bool shouldRepaint(_PelukisPenanda lama) => isi != lama.isi;
}
