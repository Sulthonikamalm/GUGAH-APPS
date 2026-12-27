import 'package:flutter/material.dart';

import '../../bersama/komponen/baris_informasi.dart';
import '../../bersama/komponen/tombol_utama.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';
import 'kartu_alarm.dart';
import 'kendali_alarm.dart';
import 'layar_ubah_alarm.dart';

class LayarDaftarAlarm extends StatefulWidget {
  const LayarDaftarAlarm({required this.kendali, super.key});

  final KendaliAlarm kendali;

  @override
  State<LayarDaftarAlarm> createState() => _LayarDaftarAlarmState();
}

class _LayarDaftarAlarmState extends State<LayarDaftarAlarm> {
  late final AppLifecycleListener _siklus;

  @override
  void initState() {
    super.initState();
    // Syarat bisa berubah selama pemilik membuka pengaturan HP.
    _siklus = AppLifecycleListener(onResume: widget.kendali.muat);
    widget.kendali.muat();
  }

  @override
  void dispose() {
    _siklus.dispose();
    super.dispose();
  }

  void _bukaUbah(Alarm? alarm) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => LayarUbahAlarm(kendali: widget.kendali, asal: alarm),
    ),
  );

  Future<void> _ubahAktif(Alarm alarm, bool aktif) async {
    final kesalahan = await widget.kendali.simpan(alarm.salin(aktif: aktif));
    if (kesalahan == null || !mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(Teks.kesalahan(kesalahan))));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListenableBuilder(
        listenable: widget.kendali,
        builder: (context, _) => switch (widget.kendali.keadaan) {
          AlarmMemuat() => const Center(child: CircularProgressIndicator()),
          AlarmGagal(:final kode) => _Gagal(
            pesan: Teks.kesalahan(kode),
            cobaLagi: widget.kendali.muat,
          ),
          final AlarmSiap siap => _Isi(
            siap: siap,
            saatDiketuk: _bukaUbah,
            saatDiaktifkan: _ubahAktif,
            bukaPengaturan: widget.kendali.bukaPengaturan,
          ),
        },
      ),
    ),
  );
}

class _Isi extends StatelessWidget {
  const _Isi({
    required this.siap,
    required this.saatDiketuk,
    required this.saatDiaktifkan,
    required this.bukaPengaturan,
  });

  final AlarmSiap siap;
  final ValueChanged<Alarm?> saatDiketuk;
  final void Function(Alarm alarm, bool aktif) saatDiaktifkan;
  final ValueChanged<JenisSyarat> bukaPengaturan;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(Jarak.sedang),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Jarak.kecil,
                vertical: Jarak.sedang,
              ),
              child: Text(Teks.alarmSaya, style: Huruf.judulLayar),
            ),
            if (siap.syaratKurang.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.all(Jarak.kecil),
                child: Text(Teks.peringatanKesiapan, style: Huruf.judul),
              ),
              for (final syarat in siap.syaratKurang)
                Padding(
                  padding: const EdgeInsets.only(bottom: Jarak.kecil),
                  child: BarisInformasi(
                    ikon: Icons.warning_amber_rounded,
                    judul: Teks.namaSyarat(syarat.jenis),
                    keterangan: Teks.ketukUntukMembuka,
                    ikonAkhir: Icons.chevron_right,
                    saatDiketuk: () => bukaPengaturan(syarat.jenis),
                  ),
                ),
              const SizedBox(height: Jarak.sedang),
            ],
            if (siap.daftarAlarm.isEmpty) const _Kosong(),
            for (final alarm in siap.daftarAlarm)
              Padding(
                key: ValueKey(alarm.id),
                padding: const EdgeInsets.only(bottom: Jarak.sedang),
                child: KartuAlarm(
                  alarm: alarm,
                  namaNada: siap.nadaUntuk(alarm.idNada).nama,
                  saatDiketuk: () => saatDiketuk(alarm),
                  saatDiaktifkan: (aktif) => saatDiaktifkan(alarm, aktif),
                ),
              ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(Jarak.sedang),
        child: TombolUtama(
          teks: Teks.tambahAlarm,
          ikon: Icons.add,
          saatDitekan: () => saatDiketuk(null),
        ),
      ),
    ],
  );
}

class _Kosong extends StatelessWidget {
  const _Kosong();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(
      horizontal: Jarak.besar,
      vertical: Jarak.raksasa * 2,
    ),
    child: Column(
      children: [
        Icon(
          Icons.bedtime_outlined,
          color: Warna.aksen,
          size: Jarak.raksasa * 2,
        ),
        SizedBox(height: Jarak.besar),
        Text(Teks.belumAdaAlarm, style: Huruf.judul),
        SizedBox(height: Jarak.kecil),
        Text(
          Teks.ajakanTambah,
          textAlign: TextAlign.center,
          style: Huruf.keterangan,
        ),
      ],
    ),
  );
}

class _Gagal extends StatelessWidget {
  const _Gagal({required this.pesan, required this.cobaLagi});

  final String pesan;
  final VoidCallback cobaLagi;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Jarak.besar),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.error_outline,
          color: Warna.aksen,
          size: Jarak.raksasa,
        ),
        const SizedBox(height: Jarak.sedang),
        Text(pesan, textAlign: TextAlign.center, style: Huruf.isi),
        const SizedBox(height: Jarak.besar),
        TombolUtama(teks: Teks.cobaLagi, saatDitekan: cobaLagi),
      ],
    ),
  );
}
