import 'package:flutter/material.dart';

import '../../bersama/komponen/baris_informasi.dart';
import '../../bersama/komponen/tombol_utama.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';
import 'kendali_alarm.dart';
import 'lembar_nada.dart';
import 'pemilih_hari.dart';
import 'pemilih_jam.dart';

class LayarUbahAlarm extends StatefulWidget {
  const LayarUbahAlarm({required this.kendali, this.asal, super.key});

  static const _panjangLabelMaksimum = 40;

  final KendaliAlarm kendali;

  /// Kosong berarti membuat alarm baru.
  final Alarm? asal;

  @override
  State<LayarUbahAlarm> createState() => _LayarUbahAlarmState();
}

class _LayarUbahAlarmState extends State<LayarUbahAlarm> {
  static const _alarmBaru = Alarm(jam: 5, menit: 0);

  late final _label = TextEditingController(text: widget.asal?.label);
  late Alarm _alarm = widget.asal ?? _alarmBaru;
  bool _berubah = false;
  bool _sibuk = false;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  void _ganti(Alarm baru) => setState(() {
    _alarm = baru;
    _berubah = true;
  });

  Future<void> _simpan() => _kerjakan(
    // Menyimpan berarti berniat memakainya, jadi alarm yang mati ikut dinyalakan.
    () => widget.kendali.simpan(
      _alarm.salin(label: _label.text.trim(), aktif: true),
    ),
  );

  Future<void> _hapus() async {
    final yakin = await _tanya(judul: Teks.yakinHapus, setuju: Teks.hapus);
    if (yakin) await _kerjakan(() => widget.kendali.hapus(_alarm.id));
  }

  Future<void> _kerjakan(Future<KodeKesalahan?> Function() tugas) async {
    setState(() => _sibuk = true);
    final kesalahan = await tugas();
    if (!mounted) return;
    if (kesalahan == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _sibuk = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(Teks.kesalahan(kesalahan))));
  }

  Future<void> _pilihNada() async {
    final idNada = await bukaLembarNada(
      context,
      kendali: widget.kendali,
      idTerpilih: _alarm.idNada,
    );
    if (idNada != null && idNada != _alarm.idNada && mounted) {
      _ganti(_alarm.salin(idNada: idNada));
    }
  }

  Future<void> _cobaKeluar(bool sudahKeluar, Object? _) async {
    if (sudahKeluar) return;
    final buang = await _tanya(
      judul: Teks.buangPerubahan,
      isi: Teks.perubahanHilang,
      setuju: Teks.buang,
      tolak: Teks.lanjutMengubah,
    );
    if (buang && mounted) Navigator.of(context).pop();
  }

  Future<bool> _tanya({
    required String judul,
    required String setuju,
    String? isi,
    String tolak = Teks.batal,
  }) async {
    final jawaban = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(judul),
        content: isi == null ? null : Text(isi),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tolak),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(setuju),
          ),
        ],
      ),
    );
    return jawaban ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final baru = widget.asal == null;
    return PopScope(
      canPop: !_berubah || _sibuk,
      onPopInvokedWithResult: _cobaKeluar,
      child: Scaffold(
        appBar: AppBar(
          title: Text(baru ? Teks.alarmBaru : Teks.ubahAlarm),
          actions: [
            if (!baru)
              IconButton(
                tooltip: Teks.hapusAlarm,
                constraints: const BoxConstraints.tightFor(
                  width: Jarak.bidangSentuh,
                  height: Jarak.bidangSentuh,
                ),
                onPressed: _sibuk ? null : _hapus,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(child: _isian()),
              Padding(
                padding: const EdgeInsets.all(Jarak.sedang),
                child: TombolUtama(
                  teks: Teks.simpanAlarm,
                  saatDitekan: _sibuk ? null : _simpan,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _isian() => ListView(
    padding: const EdgeInsets.symmetric(horizontal: Jarak.sedang),
    children: [
      PemilihJam(
        jam: _alarm.jam,
        menit: _alarm.menit,
        saatBerubah: (jam, menit) =>
            _ganti(_alarm.salin(jam: jam, menit: menit)),
      ),
      _JudulBagian(
        Teks.ulangiPada,
        keterangan: Teks.ringkasanHari(_alarm.hari),
      ),
      PemilihHari(
        terpilih: _alarm.hari,
        saatBerubah: (hari) => _ganti(_alarm.salin(hari: hari)),
      ),
      const _JudulBagian(Teks.nada),
      ListenableBuilder(
        listenable: widget.kendali,
        builder: (context, _) => BarisInformasi(
          ikon: Icons.music_note,
          judul: switch (widget.kendali.keadaan) {
            final AlarmSiap siap => siap.nadaUntuk(_alarm.idNada).nama,
            _ => Teks.pilihNada,
          },
          ikonAkhir: Icons.chevron_right,
          saatDiketuk: _pilihNada,
        ),
      ),
      const _JudulBagian(Teks.label),
      TextField(
        controller: _label,
        style: Huruf.isi,
        maxLength: LayarUbahAlarm._panjangLabelMaksimum,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() => _berubah = true),
        decoration: const InputDecoration(
          hintText: Teks.contohLabel,
          counterText: '',
        ),
      ),
      const SizedBox(height: Jarak.besar),
    ],
  );
}

class _JudulBagian extends StatelessWidget {
  const _JudulBagian(this.judul, {this.keterangan});

  final String judul;
  final String? keterangan;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Jarak.kecil,
      Jarak.besar,
      Jarak.kecil,
      Jarak.kecil + Jarak.kecil / 2,
    ),
    child: Row(
      spacing: Jarak.sedang,
      children: [
        Text(judul, style: Huruf.judul),
        if (keterangan case final keterangan?)
          Expanded(
            child: Text(
              keterangan,
              textAlign: TextAlign.end,
              style: Huruf.keterangan.copyWith(color: Warna.aksen),
            ),
          ),
      ],
    ),
  );
}
