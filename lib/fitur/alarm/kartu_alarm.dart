import 'package:flutter/material.dart';

import '../../bersama/kaca/kaca.dart';
import '../../bersama/komponen/angka_cair.dart';
import '../../bersama/komponen/sakelar_cair.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';

class KartuAlarm extends StatelessWidget {
  const KartuAlarm({
    required this.alarm,
    required this.saatDiketuk,
    required this.saatDiaktifkan,
    super.key,
  });

  final Alarm alarm;
  final VoidCallback saatDiketuk;
  final ValueChanged<bool> saatDiaktifkan;

  @override
  Widget build(BuildContext context) => Kaca(
    saatDiketuk: saatDiketuk,
    padding: const EdgeInsets.fromLTRB(
      Jarak.tepi,
      Jarak.sedang,
      Jarak.sedang,
      Jarak.sedang,
    ),
    child: Row(
      spacing: Jarak.tepi,
      children: [
        AnimatedOpacity(
          opacity: alarm.aktif ? 1 : 0.5,
          duration: Durations.medium2,
          child: AngkaCair(
            Teks.waktu(alarm.jam, alarm.menit),
            tinggi: 34,
            tebal: 0.11,
          ),
        ),
        Expanded(
          child: Text(
            [
              if (alarm.label.isNotEmpty) alarm.label,
              Teks.ringkasanHari(alarm.hari),
            ].join('\n'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Huruf.keterangan,
          ),
        ),
        SakelarCair(
          nyala: alarm.aktif,
          nama: Teks.nyalakanAlarm,
          saatBerubah: saatDiaktifkan,
        ),
      ],
    ),
  );
}
