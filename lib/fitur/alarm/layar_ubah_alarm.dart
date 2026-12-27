import 'package:flutter/material.dart';

import '../../bersama/kaca/kaca.dart';
import '../../bersama/kaca/langit.dart';
import '../../bersama/komponen/baris_informasi.dart';
import '../../bersama/komponen/daftar_memudar.dart';
import '../../bersama/komponen/tanya.dart';
import '../../bersama/komponen/tombol_utama.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';
import 'kendali_alarm.dart';
import 'layar_pilih_nada.dart';
import 'pemilih_hari.dart';
import 'pemilih_jam.dart';

class LayarUbahAlarm extends StatefulWidget {
  const LayarUbahAlarm({required this.kendali, this.asal, super.key});

  final KendaliAlarm kendali;

  /// Kosong berarti membuat alarm baru.
  final Alarm? asal;

  @override
  State<LayarUbahAlarm> createState() => _LayarUbahAlarmState();
}

class _LayarUbahAlarmState extends State<LayarUbahAlarm> {
  static const _alarmBaru = Alarm(jam: 5, menit: 0);
  static const _panjangLabelMaksimum = 40;

  late final _label = TextEditingController(text: widget.asal?.label);
  late Alarm _alarm = widget.asal ?? _alarmBaru;
  bool _berubah = false;
  bool _sibuk = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aturLangit();
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  /// Langit menunjukkan suasana pada jam yang sedang dipilih.
  void _aturLangit() =>
      Langit.dari(context).menuju(fajarPadaJam(_alarm.jam, _alarm.menit));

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
    final yakin = await tanya(
      context,
      judul: Teks.yakinHapus,
      setuju: Teks.hapus,
      tolak: Teks.batal,
    );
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
    final idNada = await Navigator.of(context).push(
      MaterialPageRoute<String>(
        builder: (_) =>
            LayarPilihNada(kendali: widget.kendali, idAwal: _alarm.idNada),
      ),
    );
    if (idNada != null && idNada != _alarm.idNada && mounted) {
      _ganti(_alarm.salin(idNada: idNada));
    }
  }

  Future<void> _cobaKeluar(bool sudahKeluar, Object? _) async {
    if (sudahKeluar) return;
    final buang = await tanya(
      context,
      judul: Teks.buangPerubahan,
      setuju: Teks.buang,
      tolak: Teks.lanjutMengubah,
    );
    if (buang && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final baru = widget.asal == null;
    return PopScope(
      canPop: !_berubah,
      onPopInvokedWithResult: _cobaKeluar,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(Jarak.sedang),
                child: Row(
                  spacing: Jarak.sedang,
                  children: [
                    TombolBundar(
                      ikon: Icons.arrow_back_rounded,
                      nama: Teks.kembali,
                      saatDitekan: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Text(
                        baru ? Teks.alarmBaru : Teks.ubahAlarm,
                        style: Huruf.judul,
                      ),
                    ),
                    if (!baru)
                      TombolBundar(
                        ikon: Icons.delete_outline_rounded,
                        nama: Teks.hapusAlarm,
                        saatDitekan: _sibuk ? null : _hapus,
                      ),
                  ],
                ),
              ),
              Expanded(child: DaftarMemudar(child: _isian())),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Jarak.tepi,
                  Jarak.sedang,
                  Jarak.tepi,
                  Jarak.sedang,
                ),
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
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Jarak.sedang),
        child: PemilihJam(
          jam: _alarm.jam,
          menit: _alarm.menit,
          saatBerubah: (jam, menit) {
            _ganti(_alarm.salin(jam: jam, menit: menit));
            _aturLangit();
          },
        ),
      ),
      const SizedBox(height: Jarak.sedang),
      PemilihHari(
        terpilih: _alarm.hari,
        saatBerubah: (hari) => _ganti(_alarm.salin(hari: hari)),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepi,
          Jarak.kecil,
          Jarak.tepi,
          Jarak.tepi,
        ),
        child: Text(
          Teks.ringkasanHari(_alarm.hari),
          textAlign: TextAlign.center,
          style: Huruf.keterangan,
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Jarak.sedang),
        child: Kaca(
          child: Column(
            children: [
              ListenableBuilder(
                listenable: widget.kendali,
                builder: (context, _) => BarisInformasi(
                  judul: Teks.nada,
                  akhir: Text(switch (widget.kendali.keadaan) {
                    final AlarmSiap siap => siap.nadaUntuk(_alarm.idNada).nama,
                    _ => '',
                  }, style: Huruf.judul.copyWith(color: Warna.aksen)),
                  saatDiketuk: _pilihNada,
                ),
              ),
              const GarisPemisah(),
              TextField(
                controller: _label,
                style: Huruf.judul,
                maxLength: _panjangLabelMaksimum,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() => _berubah = true),
                decoration: const InputDecoration(
                  hintText: Teks.contohLabel,
                  hintStyle: Huruf.keterangan,
                  counterText: '',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(Jarak.tepi),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: Jarak.raksasa),
    ],
  );
}
