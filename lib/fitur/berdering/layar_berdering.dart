import 'dart:async';

import 'package:flutter/material.dart';

import '../../bersama/komponen/tombol_tahan.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import 'kendali_berdering.dart';

/// Dirancang untuk mata yang baru terbuka: satu jam besar, satu perintah, satu tombol.
class LayarBerdering extends StatelessWidget {
  const LayarBerdering({required this.kendali, super.key});

  final KendaliBerdering kendali;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Jarak.besar),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),
              const Icon(Icons.alarm, color: Warna.aksen, size: Jarak.raksasa),
              const SizedBox(height: Jarak.besar),
              const FittedBox(child: _JamSekarang()),
              const SizedBox(height: Jarak.besar),
              Text(
                Teks.waktunyaBangun,
                textAlign: TextAlign.center,
                style: Huruf.judulLayar.copyWith(color: Warna.aksen),
              ),
              const Spacer(flex: 3),
              ListenableBuilder(
                listenable: kendali,
                builder: (context, _) {
                  final kesalahan = kendali.kesalahan;
                  return kesalahan == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(bottom: Jarak.sedang),
                          child: Text(
                            Teks.kesalahan(kesalahan),
                            textAlign: TextAlign.center,
                            style: Huruf.isi,
                          ),
                        );
                },
              ),
              TombolTahan(
                teks: Teks.jalanDarurat,
                lama: KendaliBerdering.lamaJalanDarurat,
                saatPenuh: kendali.pakaiJalanDarurat,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _JamSekarang extends StatefulWidget {
  const _JamSekarang();

  @override
  State<_JamSekarang> createState() => _JamSekarangState();
}

class _JamSekarangState extends State<_JamSekarang> {
  late final Timer _detak;
  DateTime _sekarang = DateTime.now();

  @override
  void initState() {
    super.initState();
    _detak = Timer.periodic(const Duration(seconds: 1), (_) {
      final baru = DateTime.now();
      if (baru.minute != _sekarang.minute) setState(() => _sekarang = baru);
    });
  }

  @override
  void dispose() {
    _detak.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(
    Teks.waktu(_sekarang.hour, _sekarang.minute),
    style: Huruf.jamBerdering,
  );
}
