import 'package:flutter/material.dart';

import '../teks.dart';
import '../tema.dart';

/// Tombol yang baru bekerja setelah ditahan penuh. Jari terangkat berarti mulai dari nol.
class TombolTahan extends StatefulWidget {
  const TombolTahan({
    required this.teks,
    required this.lama,
    required this.saatPenuh,
    super.key,
  });

  final String teks;
  final Duration lama;
  final VoidCallback saatPenuh;

  @override
  State<TombolTahan> createState() => _TombolTahanState();
}

class _TombolTahanState extends State<TombolTahan>
    with SingleTickerProviderStateMixin {
  // Tanpa `preserve`, setelan hapus animasi di HP mempersingkat 60 detik menjadi 3 detik.
  late final _kemajuan = AnimationController(
    vsync: this,
    duration: widget.lama,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_saatStatusBerubah);
  int? _jari;

  @override
  void dispose() {
    _kemajuan.dispose();
    super.dispose();
  }

  void _saatStatusBerubah(AnimationStatus status) {
    if (status == AnimationStatus.completed) widget.saatPenuh();
  }

  void _tekan(PointerDownEvent kejadian) {
    if (_jari != null) return;
    _jari = kejadian.pointer;
    _kemajuan.forward(from: 0);
  }

  void _lepas(PointerEvent kejadian) {
    if (kejadian.pointer != _jari) return;
    _jari = null;
    _kemajuan.reset();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _tekan,
    onPointerUp: _lepas,
    onPointerCancel: _lepas,
    child: Semantics(
      button: true,
      label: widget.teks,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Jarak.lengkung),
        child: AnimatedBuilder(
          animation: _kemajuan,
          builder: (context, _) => _Isi(
            kemajuan: _kemajuan.value,
            teks: widget.teks,
            sisaDetik: (widget.lama.inSeconds * (1 - _kemajuan.value)).ceil(),
          ),
        ),
      ),
    ),
  );
}

class _Isi extends StatelessWidget {
  const _Isi({
    required this.kemajuan,
    required this.teks,
    required this.sisaDetik,
  });

  final double kemajuan;
  final String teks;
  final int sisaDetik;

  @override
  Widget build(BuildContext context) => Container(
    height: Jarak.bidangSentuh + Jarak.besar,
    color: Warna.kartuTerang,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: kemajuan,
            heightFactor: 1,
            child: const ColoredBox(color: Warna.aksenRedup),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(kemajuan > 0 ? Teks.janganLepas : teks, style: Huruf.isi),
            Text(
              Teks.sisaDetik(sisaDetik),
              style: Huruf.keterangan.copyWith(color: Warna.aksen),
            ),
          ],
        ),
      ],
    ),
  );
}
