import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../../bersama/komponen/angka_cair.dart';
import '../../../bersama/tema.dart';
import 'permainan_bola.dart';

/// Bola yang harus diketuk atau ditebas sebelum waktunya habis.
class KejarBola extends StatefulWidget {
  const KejarBola({
    required this.hitungan,
    required this.saatSelesai,
    super.key,
  });

  final int hitungan;

  /// Benar bila kena, salah bila lolos atau terlalu sering meleset.
  final ValueChanged<bool> saatSelesai;

  @override
  State<KejarBola> createState() => _KejarBolaState();
}

class _KejarBolaState extends State<KejarBola>
    with SingleTickerProviderStateMixin {
  /// Sentuhan yang lebih lama dari ini berarti menggosok layar, bukan menebas.
  static const _tebasanTerlama = Duration(milliseconds: 350);
  static const _melesetPaling = 3;
  static const _tinggiAngka = 168.0;

  final _permainan = PermainanBola(Random());
  final _bingkai = ValueNotifier<int>(0);
  late final Ticker _detak = createTicker(_maju);
  Duration _terakhir = Duration.zero;
  Size _arena = Size.zero;
  int? _jari;
  bool _sudahKena = false;
  int _meleset = 0;
  Duration _mulaiSentuh = Duration.zero;
  Offset _letakJari = Offset.zero;

  /// Letak dan waktu bola terakhir yang kena, untuk cincin yang mengembang.
  ({Offset letak, Duration pada})? _letusan;

  @override
  void initState() {
    super.initState();
    _detak.start();
  }

  @override
  void dispose() {
    _detak.dispose();
    _bingkai.dispose();
    super.dispose();
  }

  void _lempar() {
    _meleset = 0;
    _permainan.lempar(_arena, widget.hitungan);
  }

  void _maju(Duration kini) {
    final detik =
        (kini - _terakhir).inMicroseconds / Duration.microsecondsPerSecond;
    _terakhir = kini;
    if (_permainan.maju(detik)) _gagal();
    _bingkai.value++;
  }

  void _gagal() {
    // Belum ada yang kena berarti alarmnya memang masih berbunyi penuh.
    if (widget.hitungan > 0) widget.saatSelesai(false);
    _lempar();
  }

  void _sentuh(PointerDownEvent kejadian) {
    if (_jari != null) return;
    _jari = kejadian.pointer;
    _sudahKena = false;
    _mulaiSentuh = kejadian.timeStamp;
    _letakJari = kejadian.localPosition;
    _coba(kejadian.localPosition);
  }

  void _geser(PointerMoveEvent kejadian) {
    if (kejadian.pointer != _jari) return;
    if (kejadian.timeStamp - _mulaiSentuh > _tebasanTerlama) return;
    _coba(kejadian.localPosition);
  }

  void _lepas(PointerEvent kejadian) {
    if (kejadian.pointer != _jari) return;
    _jari = null;
    if (!_sudahKena && ++_meleset >= _melesetPaling) _gagal();
  }

  void _coba(Offset letak) {
    final kena = !_sudahKena && _permainan.kena(_letakJari, letak);
    _letakJari = letak;
    if (!kena) return;
    _sudahKena = true;
    HapticFeedback.mediumImpact();
    _letusan = (letak: _permainan.letak, pada: _terakhir);
    widget.saatSelesai(true);
    _lempar();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, batas) {
      if (batas.biggest != _arena) {
        _arena = batas.biggest;
        _lempar();
      }
      return Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _sentuh,
        onPointerMove: _geser,
        onPointerUp: _lepas,
        onPointerCancel: _lepas,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: Opacity(
                opacity: 0.22,
                child: AngkaCair('${widget.hitungan}', tinggi: _tinggiAngka),
              ),
            ),
            RepaintBoundary(
              child: CustomPaint(
                painter: _PelukisBola(_permainan, _bingkai, _kembang),
              ),
            ),
          ],
        ),
      );
    },
  );

  /// Letak letusan dan kemajuannya 0 sampai 1, atau kosong bila sudah selesai.
  (Offset, double)? _kembang() {
    final letusan = _letusan;
    if (letusan == null) return null;
    final maju =
        (_terakhir - letusan.pada).inMilliseconds /
        Durations.medium4.inMilliseconds;
    return maju >= 1 ? null : (letusan.letak, maju);
  }
}

class _PelukisBola extends CustomPainter {
  _PelukisBola(this.permainan, Listenable bingkai, this.kembang)
    : super(repaint: bingkai);

  static const _jarakCincin = 9.0;
  static const _tebalCincin = 4.0;

  final PermainanBola permainan;
  final (Offset, double)? Function() kembang;

  @override
  void paint(Canvas kanvas, Size ukuran) {
    final letak = permainan.letak;
    final jari = permainan.jari;
    final bidang = Rect.fromCircle(center: letak, radius: jari);
    final cincin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _tebalCincin
      ..strokeCap = StrokeCap.round
      ..color = Warna.aksen;
    kanvas
      ..drawCircle(
        letak + const Offset(0, 10),
        jari,
        Paint()
          ..color = Warna.bayangan
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      )
      ..drawCircle(
        letak,
        jari,
        Paint()..shader = Warna.cairanAksen.createShader(bidang),
      )
      ..drawCircle(
        letak - Offset(jari * 0.32, jari * 0.36),
        jari * 0.2,
        Paint()
          ..color = Warna.kilapAngka
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      // Cincin yang memendek memberi tahu sisa waktunya.
      ..drawArc(
        bidang.inflate(_jarakCincin),
        -pi / 2,
        2 * pi * permainan.sisa,
        false,
        cincin,
      );
    if (kembang() case (final pusat, final maju)) {
      kanvas.drawCircle(
        pusat,
        jari * (1 + 1.6 * Curves.easeOut.transform(maju)),
        cincin..color = Warna.aksen.withValues(alpha: 1 - maju),
      );
    }
  }

  @override
  bool shouldRepaint(_PelukisBola lama) => permainan != lama.permainan;
}
