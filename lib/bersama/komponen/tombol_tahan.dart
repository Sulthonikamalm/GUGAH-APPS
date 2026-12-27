import 'package:flutter/material.dart';

import '../kaca/kaca.dart';
import '../teks.dart';
import '../tema.dart';

/// Tombol yang baru bekerja setelah ditahan penuh. Jari terangkat berarti mulai dari nol.
class TombolTahan extends StatefulWidget {
  const TombolTahan({
    required this.teks,
    required this.lama,
    required this.saatPenuh,
    required this.saatMaju,
    super.key,
  });

  final String teks;
  final Duration lama;
  final VoidCallback saatPenuh;

  /// Kemajuan 0 sampai 1. Ditampilkan di luar tombol karena jari menutupi tombolnya.
  final ValueChanged<double> saatMaju;

  @override
  State<TombolTahan> createState() => _TombolTahanState();
}

class _TombolTahanState extends State<TombolTahan>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kemajuan;
  int? _jari;

  @override
  void initState() {
    super.initState();
    // Tanpa `preserve`, setelan hapus animasi di HP mempersingkat 60 detik menjadi 3 detik.
    _kemajuan = AnimationController(
      vsync: this,
      duration: widget.lama,
      animationBehavior: AnimationBehavior.preserve,
    );
    _kemajuan
      ..addListener(() => widget.saatMaju(_kemajuan.value))
      ..addStatusListener(_saatStatusBerubah);
  }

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
    setState(() => _jari = kejadian.pointer);
    _kemajuan.forward(from: 0);
  }

  void _lepas(PointerEvent kejadian) {
    if (kejadian.pointer != _jari) return;
    setState(() => _jari = null);
    _kemajuan.reset();
  }

  @override
  Widget build(BuildContext context) {
    final ditahan = _jari != null;
    return Listener(
      onPointerDown: _tekan,
      onPointerUp: _lepas,
      onPointerCancel: _lepas,
      child: Semantics(
        button: true,
        label: widget.teks,
        excludeSemantics: true,
        child: AnimatedScale(
          scale: ditahan ? 1.04 : 1,
          duration: Durations.medium4,
          curve: Curves.easeOutBack,
          child: Kaca(
            isi: Warna.isiKacaTahan,
            sudut: Jarak.tinggiTombol / 2,
            child: SizedBox(
              height: Jarak.tinggiTombol,
              width: double.infinity,
              child: Center(
                child: Text(
                  ditahan ? Teks.janganLepas : widget.teks,
                  style: Huruf.tombol,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
