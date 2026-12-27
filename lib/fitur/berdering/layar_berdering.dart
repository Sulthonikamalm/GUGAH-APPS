import 'dart:async';

import 'package:flutter/material.dart';

import '../../bersama/kaca/langit.dart';
import '../../bersama/komponen/angka_cair.dart';
import '../../bersama/komponen/tombol_tahan.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import 'kendali_berdering.dart';

/// Untuk mata yang baru terbuka: satu angka besar, satu perintah, satu tombol.
/// Selama tombol ditahan, matahari terbit memenuhi layar.
class LayarBerdering extends StatefulWidget {
  const LayarBerdering({required this.kendali, super.key});

  final KendaliBerdering kendali;

  @override
  State<LayarBerdering> createState() => _LayarBerderingState();
}

class _LayarBerderingState extends State<LayarBerdering> {
  static const _fajarAwal = 0.30;

  final _kemajuan = ValueNotifier<double>(0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Langit.dari(context).menuju(_fajarAwal);
  }

  @override
  void dispose() {
    _kemajuan.dispose();
    super.dispose();
  }

  void _saatMaju(double kemajuan) {
    final langit = Langit.dari(context);
    if (kemajuan == 0) {
      langit.menuju(_fajarAwal);
    } else {
      langit.tinggiFajar.value = _fajarAwal + (1 - _fajarAwal) * kemajuan;
    }
    _kemajuan.value = kemajuan;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Jarak.tepi),
          child: Column(
            children: [
              const SizedBox(height: Jarak.raksasa),
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: _kemajuan,
                  builder: (context, kemajuan, _) => _Angka(kemajuan: kemajuan),
                ),
              ),
              ListenableBuilder(
                listenable: widget.kendali,
                builder: (context, _) {
                  final kesalahan = widget.kendali.kesalahan;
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
                saatPenuh: widget.kendali.pakaiJalanDarurat,
                saatMaju: _saatMaju,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Jam sekarang, atau sisa detik selama tombol ditahan.
class _Angka extends StatelessWidget {
  const _Angka({required this.kemajuan});

  static const _tinggi = 176.0;

  final double kemajuan;

  @override
  Widget build(BuildContext context) {
    final ditahan = kemajuan > 0;
    final sisa = (KendaliBerdering.lamaJalanDarurat.inSeconds * (1 - kemajuan))
        .ceil();
    return Column(
      children: [
        SizedBox(
          height: _tinggi,
          child: AnimatedSwitcher(
            duration: Durations.medium2,
            child: FittedBox(
              key: ValueKey(ditahan),
              fit: BoxFit.scaleDown,
              child: ditahan
                  ? AngkaCair('$sisa', tinggi: _tinggi, tebal: 0.07)
                  : const _JamSekarang(tinggi: _tinggi),
            ),
          ),
        ),
        const SizedBox(height: Jarak.tepi),
        Text(
          ditahan ? Teks.detikLagi : Teks.waktunyaBangun,
          textAlign: TextAlign.center,
          style: Huruf.pernyataan,
        ),
      ],
    );
  }
}

class _JamSekarang extends StatefulWidget {
  const _JamSekarang({required this.tinggi});

  final double tinggi;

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
  Widget build(BuildContext context) => AngkaCair(
    Teks.waktu(_sekarang.hour, _sekarang.minute),
    tinggi: widget.tinggi,
    tebal: 0.07,
  );
}
