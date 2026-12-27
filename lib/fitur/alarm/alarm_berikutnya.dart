import 'package:flutter/material.dart';

import '../../bersama/komponen/angka_cair.dart';
import '../../bersama/komponen/per_menit.dart';
import '../../bersama/komponen/sakelar_cair.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';

/// Hal yang ingin dipastikan pemilik sebelum tidur: kapan ia dibangunkan.
class AlarmBerikutnya extends StatelessWidget {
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
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: saatDiketuk,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PerMenit(
          isi: (sekarang) => Text(
            '${Teks.kapan(waktuBunyi, sekarang)}, '
            '${Teks.sisaWaktu(waktuBunyi.difference(sekarang))}',
            style: Huruf.judul,
          ),
        ),
        const SizedBox(height: Jarak.tepi),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: AngkaCair(
            Teks.waktu(alarm.jam, alarm.menit),
            tinggi: 150,
            tebal: 0.075,
          ),
        ),
        const SizedBox(height: Jarak.sedang),
        Row(
          children: [
            Expanded(
              child: Text(
                [...Teks.rincian(alarm), namaNada].join('  ·  '),
                style: Huruf.keterangan,
              ),
            ),
            SakelarCair(
              nyala: true,
              nama: Teks.nyalakanAlarm,
              saatBerubah: (_) => saatDimatikan(),
            ),
          ],
        ),
      ],
    ),
  );
}
