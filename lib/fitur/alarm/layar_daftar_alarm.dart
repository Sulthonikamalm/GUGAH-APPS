import 'package:flutter/material.dart';

import '../../bersama/kaca/kaca.dart';
import '../../bersama/kaca/langit.dart';
import '../../bersama/komponen/baris_informasi.dart';
import '../../bersama/komponen/daftar_memudar.dart';
import '../../bersama/komponen/kabarkan.dart';
import '../../bersama/komponen/tombol_utama.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';
import 'alarm_berikutnya.dart';
import 'kartu_alarm.dart';
import 'kendali_alarm.dart';
import 'layar_ubah_alarm.dart';

class LayarDaftarAlarm extends StatefulWidget {
  const LayarDaftarAlarm({
    required this.kendali,
    required this.aturGetaran,
    super.key,
  });

  final KendaliAlarm kendali;
  final AturGetaran aturGetaran;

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
    widget.kendali
      ..addListener(_aturLangit)
      ..muat();
  }

  @override
  void dispose() {
    widget.kendali.removeListener(_aturLangit);
    _siklus.dispose();
    super.dispose();
  }

  /// Ufuk makin terang saat alarm berikutnya makin dekat.
  void _aturLangit() {
    final keadaan = widget.kendali.keadaan;
    if (keadaan is! AlarmSiap || !mounted) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    const terjauh = 12.0, paling = 0.36, redup = 0.14;
    final waktu = keadaan.berikutnya?.waktuBunyi;
    final sisaJam = waktu == null
        ? terjauh
        : waktu.difference(DateTime.now()).inMinutes / Duration.minutesPerHour;
    final dekat = 1 - (sisaJam / terjauh).clamp(0.0, 1.0);
    Langit.dari(context).menuju(redup + (paling - redup) * dekat);
  }

  Future<void> _bukaUbah(Alarm? alarm) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LayarUbahAlarm(
          kendali: widget.kendali,
          aturGetaran: widget.aturGetaran,
          asal: alarm,
        ),
      ),
    );
    if (mounted) _aturLangit();
  }

  Future<void> _kabarkanBilaGagal(Future<KodeKesalahan?> tugas) async {
    final kesalahan = await tugas;
    if (kesalahan != null && mounted) {
      kabarkan(context, Teks.kesalahan(kesalahan));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListenableBuilder(
        listenable: widget.kendali,
        builder: (context, _) => switch (widget.kendali.keadaan) {
          AlarmMemuat() => const SizedBox.shrink(),
          AlarmGagal(:final kode) => _Gagal(
            pesan: Teks.kesalahan(kode),
            cobaLagi: widget.kendali.muat,
          ),
          final AlarmSiap siap => _Isi(
            siap: siap,
            saatDiketuk: _bukaUbah,
            saatDiaktifkan: (alarm, aktif) => _kabarkanBilaGagal(
              widget.kendali.simpan(alarm.salin(aktif: aktif)),
            ),
            bukaPengaturan: (jenis) =>
                _kabarkanBilaGagal(widget.kendali.bukaPengaturan(jenis)),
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

  static const _ruangTombol = Jarak.tinggiTombol + Jarak.besar * 2;

  final AlarmSiap siap;
  final ValueChanged<Alarm?> saatDiketuk;
  final void Function(Alarm alarm, bool aktif) saatDiaktifkan;
  final ValueChanged<JenisSyarat> bukaPengaturan;

  @override
  Widget build(BuildContext context) {
    final berikutnya = siap.berikutnya;
    final utama = siap.daftarAlarm
        .where((alarm) => alarm.id == berikutnya?.idAlarm)
        .firstOrNull;
    final lainnya = [
      for (final alarm in siap.daftarAlarm)
        if (alarm != utama) alarm,
    ];
    return Stack(
      children: [
        DaftarMemudar(
          tertutup: Jarak.tinggiTombol,
          child: ListView(
            padding: const EdgeInsets.only(
              top: Jarak.raksasa,
              bottom: _ruangTombol + Jarak.sedang,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Jarak.tepi),
                child: berikutnya == null || utama == null
                    ? const Text(Teks.tanpaAlarm, style: Huruf.pernyataan)
                    : AlarmBerikutnya(
                        alarm: utama,
                        waktuBunyi: berikutnya.waktuBunyi,
                        namaNada: siap.nadaUntuk(utama.idNada).nama,
                        saatDiketuk: () => saatDiketuk(utama),
                        saatDimatikan: () => saatDiaktifkan(utama, false),
                      ),
              ),
              const SizedBox(height: Jarak.raksasa),
              if (siap.syaratKurang.isNotEmpty)
                _bagian(
                  Teks.peringatanKesiapan,
                  Kaca(
                    child: Column(
                      children: [
                        for (final (urutan, syarat)
                            in siap.syaratKurang.indexed) ...[
                          if (urutan > 0) const GarisPemisah(),
                          BarisInformasi(
                            judul: Teks.namaSyarat(syarat.jenis),
                            akhir: const Icon(
                              Icons.arrow_outward_rounded,
                              color: Warna.aksen,
                            ),
                            saatDiketuk: () => bukaPengaturan(syarat.jenis),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              if (lainnya.isNotEmpty)
                _bagian(
                  Teks.alarmLain,
                  Column(
                    spacing: Jarak.sedang * 0.75,
                    children: [
                      for (final alarm in lainnya)
                        KartuAlarm(
                          key: ValueKey(alarm.id),
                          alarm: alarm,
                          saatDiketuk: () => saatDiketuk(alarm),
                          saatDiaktifkan: (aktif) =>
                              saatDiaktifkan(alarm, aktif),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          left: Jarak.tepi,
          right: Jarak.tepi,
          bottom: Jarak.sedang,
          child: TombolUtama(
            teks: Teks.alarmBaru,
            saatDitekan: () => saatDiketuk(null),
          ),
        ),
      ],
    );
  }

  Widget _bagian(String judul, Widget isi) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Jarak.sedang,
      0,
      Jarak.sedang,
      Jarak.besar,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Jarak.sedang * 0.75,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: Jarak.kecil),
          child: Text(judul, style: Huruf.keterangan),
        ),
        isi,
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
    padding: const EdgeInsets.all(Jarak.tepi),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Jarak.raksasa),
        Expanded(child: Text(pesan, style: Huruf.judul)),
        TombolUtama(teks: Teks.cobaLagi, saatDitekan: cobaLagi),
      ],
    ),
  );
}
