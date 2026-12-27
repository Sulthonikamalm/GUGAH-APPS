import 'dart:ui';

import 'package:flutter/material.dart';

import '../tema.dart';

/// Langit bersama yang menjadi latar semua layar dan dibiaskan oleh setiap kaca.
class Langit extends InheritedWidget {
  const Langit._({
    required this.tinggiFajar,
    required this.program,
    required super.child,
  });

  /// 0 berarti malam pekat, 1 berarti matahari terbit.
  final AnimationController tinggiFajar;

  /// Kosong saat HP tidak mendukung shader. Tampilan lalu memakai warna polos.
  final FragmentProgram? program;

  static Langit dari(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Langit>()!;

  /// Gagal memuat shader tidak boleh menghalangi pemilik menghentikan alarm.
  static Future<FragmentProgram?> muatProgram() async {
    try {
      return await FragmentProgram.fromAsset('shaders/kaca.frag');
    } on Exception catch (salah) {
      debugPrint('Shader kaca tidak didukung, memakai warna polos: $salah');
      return null;
    }
  }

  void menuju(double tinggi) => tinggiFajar.animateTo(
    tinggi,
    duration: const Duration(milliseconds: 1100),
    curve: Curves.easeOutCubic,
  );

  @override
  bool updateShouldNotify(Langit lama) => program != lama.program;
}

/// Letak ufuk untuk jam tertentu: gelap di malam hari, terang mulai menjelang fajar.
double fajarPadaJam(int jam, int menit) {
  const terbit = 5.5, terbenam = 18.0, peralihan = 2.0;
  const malam = 0.10, siang = 0.46;
  final waktu = jam + menit / 60;
  final pagi = ((waktu - terbit) / peralihan + 0.7).clamp(0.0, 1.0);
  final petang = ((terbenam - waktu) / peralihan + 0.7).clamp(0.0, 1.0);
  return lerpDouble(malam, siang, Curves.easeInOut.transform(pagi * petang))!;
}

class LatarLangit extends StatefulWidget {
  const LatarLangit({required this.program, required this.child, super.key});

  final FragmentProgram? program;
  final Widget child;

  @override
  State<LatarLangit> createState() => _LatarLangitState();
}

class _LatarLangitState extends State<LatarLangit>
    with SingleTickerProviderStateMixin {
  late final _tinggiFajar = AnimationController(vsync: this, value: 0.1);
  late final _shader = widget.program?.fragmentShader();

  @override
  void dispose() {
    _tinggiFajar.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Langit._(
    tinggiFajar: _tinggiFajar,
    program: widget.program,
    child: Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _PelukisLangit(
              _shader,
              _tinggiFajar,
              MediaQuery.devicePixelRatioOf(context),
            ),
          ),
        ),
        widget.child,
      ],
    ),
  );
}

class _PelukisLangit extends CustomPainter {
  _PelukisLangit(this._shader, this._tinggiFajar, this._rasio)
    : super(repaint: _tinggiFajar);

  final FragmentShader? _shader;
  final Animation<double> _tinggiFajar;
  final double _rasio;

  @override
  void paint(Canvas kanvas, Size ukuran) {
    final bidang = Offset.zero & ukuran;
    final shader = _shader;
    final cat = Paint();
    if (shader == null) {
      cat.shader = Warna.langitPolos.createShader(bidang);
    } else {
      isiShader(
        shader,
        layar: ukuran,
        fajar: _tinggiFajar.value,
        rasio: _rasio,
      );
      cat.shader = shader;
    }
    kanvas.drawRect(bidang, cat);
  }

  @override
  bool shouldRepaint(_PelukisLangit lama) => _rasio != lama._rasio;
}

/// Mengisi seluruh nilai `kaca.frag`. Urutannya mengikuti deklarasi uniform di sana.
void isiShader(
  FragmentShader shader, {
  required Size layar,
  required double fajar,
  required double rasio,
  Offset asal = Offset.zero,
  Size panel = Size.zero,
  double sudut = 0,
  double tebal = 1,
  Color isi = Colors.transparent,
}) {
  final nilai = [
    layar.width,
    layar.height,
    asal.dx,
    asal.dy,
    panel.width,
    panel.height,
    sudut,
    tebal,
    fajar,
    rasio,
    isi.r,
    isi.g,
    isi.b,
    isi.a,
  ];
  for (final (urutan, angka) in nilai.indexed) {
    shader.setFloat(urutan, angka);
  }
}
