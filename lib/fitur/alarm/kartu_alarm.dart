import 'package:flutter/material.dart';

import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';

class KartuAlarm extends StatelessWidget {
  const KartuAlarm({
    required this.alarm,
    required this.namaNada,
    required this.saatDiketuk,
    required this.saatDiaktifkan,
    super.key,
  });

  final Alarm alarm;
  final String namaNada;
  final VoidCallback saatDiketuk;
  final ValueChanged<bool> saatDiaktifkan;

  @override
  Widget build(BuildContext context) {
    final warnaJam = alarm.aktif ? Warna.teks : Warna.teksRedup;
    final jam = Teks.waktu(alarm.jam, alarm.menit);
    return Material(
      color: Warna.kartu,
      borderRadius: BorderRadius.circular(Jarak.besar),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: saatDiketuk,
        child: Padding(
          padding: const EdgeInsets.all(Jarak.sedang + Jarak.kecil / 2),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(jam, style: Huruf.jamKartu.copyWith(color: warnaJam)),
                    const SizedBox(height: Jarak.kecil / 2),
                    Text(
                      Teks.ringkasanHari(alarm.hari),
                      style: Huruf.isi.copyWith(
                        color: alarm.aktif ? Warna.aksen : Warna.teksRedup,
                      ),
                    ),
                    const SizedBox(height: Jarak.kecil / 2),
                    Text(
                      [
                        if (alarm.label.isNotEmpty) alarm.label,
                        namaNada,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Huruf.keterangan,
                    ),
                  ],
                ),
              ),
              Semantics(
                label: jam,
                child: Switch(value: alarm.aktif, onChanged: saatDiaktifkan),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
