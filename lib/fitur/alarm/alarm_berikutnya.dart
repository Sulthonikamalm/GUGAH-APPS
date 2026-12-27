import 'dart:async';

import 'package:flutter/material.dart';

import '../../bersama/komponen/angka_cair.dart';
import '../../bersama/komponen/sakelar_cair.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';

/// Hal yang ingin dipastikan pemilik sebelum tidur: kapan ia dibangunkan.
class AlarmBerikutnya extends StatefulWidget {
  const AlarmBerikutnya({
    required this.alarm,
    required this.waktuBunyi,
    required this.namaNada,
    required this.saatDiketuk,
    required this.saatDimatikan,
    super.key,
  });

  final Alarm alarm;
  final DateTime waktuBunyi;
  final String namaNada;
  final VoidCallback saatDiketuk;
  final VoidCallback saatDimatikan;

  @override
  State<AlarmBerikutnya> createState() => _AlarmBerikutnyaState();
}

class _AlarmBerikutnyaState extends State<AlarmBerikutnya> {
  static const _tinggiAngka = 150.0;

  late final Timer _detak = Timer.periodic(
    const Duration(seconds: 15),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _detak;
  }

  @override
  void dispose() {
    _detak.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alarm = widget.alarm;
    final sekarang = DateTime.now();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.saatDiketuk,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${Teks.kapan(widget.waktuBunyi, sekarang)}, '
            '${Teks.sisaWaktu(widget.waktuBunyi.difference(sekarang))}',
            style: Huruf.judul,
          ),
          const SizedBox(height: Jarak.tepi),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: AngkaCair(
              Teks.waktu(alarm.jam, alarm.menit),
              tinggi: _tinggiAngka,
              tebal: 0.075,
            ),
          ),
          const SizedBox(height: Jarak.sedang),
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    if (alarm.label.isNotEmpty) alarm.label,
                    Teks.ringkasanHari(alarm.hari),
                    widget.namaNada,
                  ].join('  ·  '),
                  style: Huruf.keterangan,
                ),
              ),
              SakelarCair(
                nyala: true,
                nama: Teks.nyalakanAlarm,
                saatBerubah: (_) => widget.saatDimatikan(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
