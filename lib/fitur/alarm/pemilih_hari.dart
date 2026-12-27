import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../bersama/teks.dart';
import '../../bersama/tema.dart';

/// Tujuh hari selebar layar. Hari terpilih yang bersebelahan menyatu seperti tetesan air,
/// jadi "Senin sampai Jumat" terbaca sebagai satu bentuk.
class PemilihHari extends StatefulWidget {
  const PemilihHari({
    required this.terpilih,
    required this.saatBerubah,
    super.key,
  });

  /// Selalu urut dari Senin.
  final List<int> terpilih;
  final ValueChanged<List<int>> saatBerubah;

  @override
  State<PemilihHari> createState() => _PemilihHariState();
}

class _PemilihHariState extends State<PemilihHari>
    with SingleTickerProviderStateMixin {
  static const _tinggi = Jarak.bidangSentuh + Jarak.sedang;

  late final _alir = AnimationController(
    vsync: this,
    duration: Durations.medium4,
    value: 1,
  );
  late List<double> _dari = _isi(widget.terpilih);

  static List<double> _isi(List<int> terpilih) => [
    for (var hari = 1; hari <= DateTime.daysPerWeek; hari++)
      terpilih.contains(hari) ? 1 : 0,
  ];

  List<double> get _kini {
    final ke = _isi(widget.terpilih);
    final maju = Curves.easeOutBack.transform(_alir.value);
    return [
      for (final (urutan, awal) in _dari.indexed)
        lerpDouble(awal, ke[urutan], maju)!,
    ];
  }

  @override
  void dispose() {
    _alir.dispose();
    super.dispose();
  }

  void _balik(int hari) {
    HapticFeedback.selectionClick();
    _dari = _kini;
    widget.saatBerubah(
      widget.terpilih.contains(hari)
          ? [
              for (final satu in widget.terpilih)
                if (satu != hari) satu,
            ]
          : ([...widget.terpilih, hari]..sort()),
    );
    _alir.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _tinggi,
    child: AnimatedBuilder(
      animation: _alir,
      builder: (context, child) => CustomPaint(
        painter: _PelukisTetesan(_kini, _alir.value),
        child: child,
      ),
      child: Row(
        children: [
          for (var hari = 1; hari <= DateTime.daysPerWeek; hari++)
            Expanded(child: _hari(hari)),
        ],
      ),
    ),
  );

  Widget _hari(int hari) {
    final terpilih = widget.terpilih.contains(hari);
    return Semantics(
      button: true,
      selected: terpilih,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _balik(hari),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: Durations.short4,
            style: Huruf.keterangan.copyWith(
              color: terpilih ? Warna.diAtasAksen : Warna.teks,
              fontWeight: terpilih ? FontWeight.w600 : FontWeight.w400,
            ),
            child: Text(Teks.namaHari(hari), textScaler: TextScaler.noScaling),
          ),
        ),
      ),
    );
  }
}

class _PelukisTetesan extends CustomPainter {
  const _PelukisTetesan(this.isi, this._waktu);

  static const _jari = 24.0;

  /// Kepenuhan setiap hari, 0 sampai sedikit di atas 1 saat memantul.
  final List<double> isi;
  final double _waktu;

  @override
  void paint(Canvas kanvas, Size ukuran) {
    final lebar = ukuran.width / isi.length;
    final tengah = ukuran.height / 2;
    var bentuk = Path();
    for (final (urutan, penuh) in isi.indexed) {
      if (penuh <= 0) continue;
      final x = lebar * (urutan + 0.5);
      final jari = _jari * penuh;
      bentuk = Path.combine(
        PathOperation.union,
        bentuk,
        Path()
          ..addOval(Rect.fromCircle(center: Offset(x, tengah), radius: jari)),
      );
      final sebelah = urutan + 1 < isi.length ? isi[urutan + 1] : 0.0;
      final sambung = (penuh < sebelah ? penuh : sebelah).clamp(0.0, 1.0);
      // Leher tetesan baru terbentuk saat keduanya cukup besar untuk bersentuhan.
      final leher = (sambung - 0.55) / 0.45;
      if (leher <= 0) continue;
      final tinggi = _jari * sambung;
      final cekung = tinggi * (2 * leher - 1);
      bentuk = Path.combine(
        PathOperation.union,
        bentuk,
        Path()
          ..moveTo(x, tengah - tinggi)
          ..quadraticBezierTo(
            x + lebar / 2,
            tengah - cekung,
            x + lebar,
            tengah - tinggi,
          )
          ..lineTo(x + lebar, tengah + tinggi)
          ..quadraticBezierTo(
            x + lebar / 2,
            tengah + cekung,
            x,
            tengah + tinggi,
          )
          ..close(),
      );
    }
    final bidang = Rect.fromLTWH(0, tengah - _jari, ukuran.width, _jari * 2);
    kanvas
      ..drawPath(
        bentuk.shift(const Offset(0, 6)),
        Paint()
          ..color = Warna.bayangan
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawPath(
        bentuk,
        Paint()..shader = Warna.cairanAksen.createShader(bidang),
      )
      ..drawPath(
        bentuk,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..shader = Warna.angkaKaca.createShader(bidang)
          ..color = Colors.black.withValues(alpha: 0.55),
      );
  }

  @override
  bool shouldRepaint(_PelukisTetesan lama) =>
      _waktu != lama._waktu || isi != lama.isi;
}
