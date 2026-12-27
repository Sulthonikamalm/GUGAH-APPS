import 'package:flutter/material.dart';

import '../tema.dart';

/// Angka khas Gugah, digambar sebagai pipa kaca dan bukan huruf bawaan HP.
class AngkaCair extends StatelessWidget {
  const AngkaCair(
    this.teks, {
    required this.tinggi,
    this.tebal = 0.085,
    this.redup = false,
    super.key,
  });

  /// Hanya angka dan titik.
  final String teks;
  final double tinggi;

  /// Tebal goresan terhadap tinggi angka.
  final double tebal;
  final bool redup;

  @override
  Widget build(BuildContext context) {
    final pelukis = _PelukisAngka(teks, tebal, redup);
    return Semantics(
      label: teks,
      child: CustomPaint(size: pelukis.ukuran(tinggi), painter: pelukis),
    );
  }
}

class _PelukisAngka extends CustomPainter {
  const _PelukisAngka(this.teks, this.tebal, this.redup);

  static const _jarakAntar = 21.0;

  final String teks;
  final double tebal;
  final bool redup;

  double get _goresan => tebal * 100;

  Size ukuran(double tinggi) {
    var lebar = -_jarakAntar + _goresan;
    for (final satu in teks.split('')) {
      lebar += _bentuk[satu]!.lebar + _jarakAntar;
    }
    return Size(lebar, 100 + _goresan) * (tinggi / (100 + _goresan));
  }

  @override
  void paint(Canvas kanvas, Size ukuran) {
    final bidang = Rect.fromLTWH(0, -_goresan / 2, 1, 100 + _goresan);
    final badan = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _goresan
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = (redup ? Warna.angkaRedup : Warna.angkaKaca).createShader(
        bidang,
      );
    final kilap = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _goresan * 0.16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Warna.kilapAngka;

    kanvas
      ..scale(ukuran.height / (100 + _goresan))
      ..translate(_goresan / 2, _goresan / 2);
    for (final satu in teks.split('')) {
      final bentuk = _bentuk[satu]!;
      kanvas.drawPath(bentuk.jalur, badan);
      if (!redup) {
        kanvas
          ..save()
          ..translate(-_goresan * 0.2, -_goresan * 0.2)
          ..drawPath(bentuk.jalur, kilap)
          ..restore();
      }
      kanvas.translate(bentuk.lebar + _jarakAntar, 0);
    }
  }

  @override
  bool shouldRepaint(_PelukisAngka lama) =>
      teks != lama.teks || tebal != lama.tebal || redup != lama.redup;
}

typedef _Bentuk = ({double lebar, Path jalur});

/// Garis tengah setiap angka pada kisi setinggi 100.
final Map<String, _Bentuk> _bentuk = {
  '0': (
    lebar: 56,
    jalur: Path()
      ..addRRect(RRect.fromLTRBR(0, 0, 56, 100, const Radius.circular(28))),
  ),
  '1': (
    lebar: 24,
    jalur: Path()
      ..moveTo(0, 17)
      ..quadraticBezierTo(15, 12, 24, 0)
      ..lineTo(24, 100),
  ),
  '2': (
    lebar: 54,
    jalur: Path()
      ..moveTo(1, 27)
      ..cubicTo(1, 11, 12, 0, 27, 0)
      ..cubicTo(42, 0, 53, 11, 53, 26)
      ..cubicTo(53, 50, 24, 66, 0, 100)
      ..lineTo(54, 100),
  ),
  '3': (
    lebar: 55,
    jalur: Path()
      ..moveTo(3, 20)
      ..cubicTo(7, 7, 16, 0, 28, 0)
      ..cubicTo(43, 0, 52, 10, 52, 23)
      ..cubicTo(52, 37, 42, 46, 26, 46)
      ..cubicTo(44, 46, 55, 57, 55, 73)
      ..cubicTo(55, 89, 43, 100, 27, 100)
      ..cubicTo(13, 100, 3, 92, 0, 78),
  ),
  '4': (
    lebar: 58,
    jalur: Path()
      ..moveTo(36, 0)
      ..lineTo(1, 66)
      ..quadraticBezierTo(-1, 71, 5, 71)
      ..lineTo(58, 71)
      ..moveTo(43, 45)
      ..lineTo(43, 100),
  ),
  '5': (
    lebar: 55,
    jalur: Path()
      ..moveTo(49, 0)
      ..lineTo(13, 0)
      ..quadraticBezierTo(8, 0, 7.5, 5)
      ..lineTo(4, 47)
      ..cubicTo(11, 40, 19, 37, 28, 37)
      ..cubicTo(44, 37, 55, 50, 55, 68)
      ..cubicTo(55, 87, 43, 100, 27, 100)
      ..cubicTo(14, 100, 4, 93, 0, 81),
  ),
  '6': (lebar: 56, jalur: _enam()),
  '7': (
    lebar: 52,
    jalur: Path()
      ..moveTo(0, 0)
      ..lineTo(47, 0)
      ..quadraticBezierTo(53, 0, 51, 5)
      ..lineTo(16, 100),
  ),
  '8': (
    lebar: 56,
    jalur: Path()
      ..addOval(const Rect.fromLTRB(4, 0, 52, 46))
      ..addOval(const Rect.fromLTRB(0, 46, 56, 100)),
  ),
  // Sembilan adalah enam yang diputar setengah lingkaran.
  '9': (
    lebar: 56,
    jalur: _enam().transform(
      (Matrix4.translationValues(
        56,
        100,
        0,
      )..rotateZ(3.141592653589793)).storage,
    ),
  ),
  '.': (
    lebar: 1,
    jalur: Path()
      ..moveTo(0, 99.5)
      ..lineTo(0.5, 100),
  ),
};

Path _enam() => Path()
  ..moveTo(41, 0)
  ..cubicTo(19, 22, 0, 46, 0, 72)
  ..cubicTo(0, 88, 12, 100, 28, 100)
  ..cubicTo(44, 100, 56, 88, 56, 72)
  ..cubicTo(56, 56, 44, 44, 28, 44)
  ..cubicTo(14, 44, 4, 53, 1, 65);
