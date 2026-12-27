import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bersama/kaca/langit.dart';
import 'bersama/teks.dart';
import 'bersama/tema.dart';
import 'fitur/alarm/kendali_alarm.dart';
import 'fitur/alarm/layar_daftar_alarm.dart';
import 'fitur/berdering/kendali_berdering.dart';
import 'fitur/berdering/layar_berdering.dart';
import 'fitur/getaran/layar_atur_getaran.dart';
import 'jembatan/jembatan.dart';

class AplikasiGugah extends StatefulWidget {
  const AplikasiGugah({required this.jembatan, this.programKaca, super.key});

  final Jembatan jembatan;
  final FragmentProgram? programKaca;

  @override
  State<AplikasiGugah> createState() => _AplikasiGugahState();
}

class _AplikasiGugahState extends State<AplikasiGugah> {
  final _kunciNavigator = GlobalKey<NavigatorState>();
  late final _kendaliAlarm = KendaliAlarm(widget.jembatan);
  late final _kendaliBerdering = KendaliBerdering(widget.jembatan);
  Route<void>? _ruteBerdering;

  @override
  void initState() {
    super.initState();
    _kendaliBerdering
      ..addListener(_ikutiDering)
      ..pantau();
  }

  @override
  void dispose() {
    _kendaliBerdering.dispose();
    _kendaliAlarm.dispose();
    super.dispose();
  }

  /// Layar Berdering menutupi layar apa pun selama sesi dering berjalan.
  void _ikutiDering() {
    if (!mounted) return;
    final navigator = _kunciNavigator.currentState;
    if (navigator == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ikutiDering());
      return;
    }
    final rute = _ruteBerdering;
    final berdering = _kendaliBerdering.keadaan != null;
    if (berdering && rute == null) {
      final baru = MaterialPageRoute<void>(
        builder: (_) => LayarBerdering(kendali: _kendaliBerdering),
      );
      _ruteBerdering = baru;
      navigator.push(baru);
    } else if (!berdering && rute != null) {
      _ruteBerdering = null;
      navigator.removeRoute(rute);
      _kendaliAlarm.muat();
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: Teks.namaAplikasi,
    navigatorKey: _kunciNavigator,
    theme: temaGugah(),
    // Satu langit di belakang Navigator, jadi tidak berganti saat berpindah layar.
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: LatarLangit(program: widget.programKaca, child: child!),
    ),
    home: LayarDaftarAlarm(
      kendali: _kendaliAlarm,
      aturGetaran: (context, nada, getar) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => LayarAturGetaran(
            jembatan: widget.jembatan,
            nada: nada,
            awal: getar,
          ),
        ),
      ),
    ),
  );
}
