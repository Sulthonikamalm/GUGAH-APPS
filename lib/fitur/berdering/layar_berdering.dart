import 'package:flutter/material.dart';

import '../../bersama/kaca/kaca.dart';
import '../../bersama/kaca/langit.dart';
import '../../bersama/komponen/angka_cair.dart';
import '../../bersama/komponen/berdetak.dart';
import '../../bersama/komponen/tombol_tahan.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';
import 'fokus/tantangan_fokus.dart';
import 'kendali_berdering.dart';

/// Untuk mata yang baru terbuka: satu angka besar, satu perintah, dan catatan dari diri sendiri.
/// Setiap tantangan yang maju menaikkan matahari.
class LayarBerdering extends StatefulWidget {
  const LayarBerdering({required this.kendali, super.key});

  final KendaliBerdering kendali;

  @override
  State<LayarBerdering> createState() => _LayarBerderingState();
}

class _LayarBerderingState extends State<LayarBerdering> {
  /// Kemajuan tombol yang sedang ditahan, 0 bila tidak ada.
  final _ditahan = ValueNotifier<double>(0);
  Tahap? _tahapTampil;

  @override
  void initState() {
    super.initState();
    _tahapTampil = widget.kendali.keadaan?.tahap;
    widget.kendali.addListener(_ikutiTahap);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aturLangit();
  }

  @override
  void dispose() {
    widget.kendali.removeListener(_ikutiTahap);
    _ditahan.dispose();
    super.dispose();
  }

  void _ikutiTahap() {
    final tahap = widget.kendali.keadaan?.tahap;
    // Tombol yang hilang selagi ditahan tidak sempat mengabarkan bahwa ia dilepas.
    if (tahap != _tahapTampil) _ditahan.value = 0;
    _tahapTampil = tahap;
    _aturLangit();
  }

  /// Tombol tahap lama masih berdetak sekali lagi sebelum hilang, dan detak itu diabaikan.
  ValueChanged<double> _catatTahan(Tahap tahap) => (kemajuan) {
    if (tahap == _tahapTampil) _ditahan.value = kemajuan;
  };

  void _aturLangit() {
    final keadaan = widget.kendali.keadaan;
    if (keadaan != null) Langit.dari(context).menuju(_fajar(keadaan));
  }

  static double _fajar(KeadaanDering keadaan) {
    final bagian = keadaan.target == 0
        ? 0.0
        : keadaan.hitungan / keadaan.target;
    return switch (keadaan.tahap) {
      Tahap.goyang => 0.28 + 0.2 * bagian,
      Tahap.hitung || Tahap.bola => 0.34 + 0.3 * bagian,
      Tahap.langkah => 0.48 + 0.24 * bagian,
      // Lebih tinggi dari ini membuat tulisan perintah sulit dibaca.
      Tahap.jedaCek => 0.76,
      _ => 0.5,
    };
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Jarak.tepi),
          child: ListenableBuilder(
            listenable: widget.kendali,
            builder: (context, _) {
              final keadaan = widget.kendali.keadaan;
              return keadaan == null
                  ? const SizedBox.shrink()
                  : _isi(keadaan, widget.kendali.kesalahan);
            },
          ),
        ),
      ),
    ),
  );

  Widget _isi(KeadaanDering keadaan, KodeKesalahan? kesalahan) => Column(
    children: [
      const SizedBox(height: Jarak.sedang),
      Berdetak(
        isi: (sekarang) => AngkaCair(
          Teks.waktu(sekarang.hour, sekarang.minute),
          tinggi: 40,
          tebal: 0.1,
        ),
      ),
      const SizedBox(height: Jarak.besar),
      Expanded(
        child: ValueListenableBuilder(
          valueListenable: _ditahan,
          builder: (context, ditahan, catatan) {
            final darurat = ditahan > 0 && keadaan.tahap != Tahap.cekUlang;
            if (keadaan.tahap.diLayar && !darurat) {
              return TantanganFokus(
                key: ValueKey(keadaan.tahap),
                keadaan: keadaan,
                saatSelesai: (benar) =>
                    widget.kendali.laporkanTantangan(benar: benar),
              );
            }
            return Column(
              spacing: Jarak.besar,
              children: [
                darurat
                    ? _AngkaBesar(
                        angka: '${_sisaTahan(ditahan)}',
                        perintah: Teks.janganLepas,
                        keterangan: Teks.detikLagi,
                      )
                    : _tahap(keadaan),
                Expanded(child: catatan!),
              ],
            );
          },
          child: _Catatan(keadaan.catatan),
        ),
      ),
      if (kesalahan != null)
        Padding(
          padding: const EdgeInsets.only(bottom: Jarak.sedang),
          child: Text(
            Teks.kesalahan(kesalahan),
            textAlign: TextAlign.center,
            style: Huruf.isi,
          ),
        ),
      ?_tombol(keadaan.tahap),
    ],
  );

  static int _sisaTahan(double ditahan) =>
      (KendaliBerdering.lamaJalanDarurat.inSeconds * (1 - ditahan)).ceil();

  Widget _tahap(KeadaanDering keadaan) => switch (keadaan.tahap) {
    Tahap.goyang => _AngkaBesar(
      angka: '${keadaan.hitungan}',
      perintah: Teks.goyangkan,
      keterangan: Teks.dariTarget(keadaan.tahap, keadaan.target),
    ),
    Tahap.langkah => _AngkaBesar(
      angka: '${keadaan.hitungan}',
      perintah: Teks.jalanSekarang,
      keterangan: Teks.dariTarget(keadaan.tahap, keadaan.target),
    ),
    Tahap.jedaCek => _mundur(
      Teks.tetapBangun,
      Teks.menujuCekUlang,
      Teks.menitDetik,
    ),
    _ => _mundur(Teks.masihBangun, Teks.sebelumBerbunyi, (sisa) => '$sisa'),
  };

  Widget _mundur(
    String perintah,
    String keterangan,
    String Function(int sisaDetik) tulis,
  ) => Berdetak(
    isi: (sekarang) {
      final sisa = widget.kendali.tenggat?.difference(sekarang).inSeconds ?? 0;
      return _AngkaBesar(
        angka: tulis(sisa < 0 ? 0 : sisa),
        perintah: perintah,
        keterangan: keterangan,
      );
    },
  );

  Widget? _tombol(Tahap tahap) => switch (tahap) {
    Tahap.jedaCek => null,
    Tahap.cekUlang => TombolTahan(
      key: const ValueKey(Teks.sudahBangun),
      teks: Teks.sudahBangun,
      lama: KendaliBerdering.lamaMenjawab,
      saatPenuh: widget.kendali.jawabCekUlang,
      saatMaju: _catatTahan(tahap),
    ),
    _ => TombolTahan(
      key: const ValueKey(Teks.jalanDarurat),
      teks: Teks.jalanDarurat,
      lama: KendaliBerdering.lamaJalanDarurat,
      saatPenuh: widget.kendali.pakaiJalanDarurat,
      saatMaju: _catatTahan(tahap),
    ),
  };
}

class _AngkaBesar extends StatelessWidget {
  const _AngkaBesar({
    required this.angka,
    required this.perintah,
    required this.keterangan,
  });

  static const _tinggi = 168.0;

  final String angka;
  final String perintah;
  final String keterangan;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: _tinggi,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: AngkaCair(angka, tinggi: _tinggi, tebal: 0.07),
        ),
      ),
      const SizedBox(height: Jarak.kecil),
      Text(keterangan, style: Huruf.isi),
      const SizedBox(height: Jarak.sedang),
      Text(perintah, textAlign: TextAlign.center, style: Huruf.pernyataan),
    ],
  );
}

/// Pesan dari pemilik untuk dirinya sendiri, ditulis malam sebelumnya.
class _Catatan extends StatelessWidget {
  const _Catatan(this.catatan);

  final String catatan;

  @override
  Widget build(BuildContext context) => catatan.isEmpty
      ? const SizedBox.shrink()
      : SingleChildScrollView(
          child: Kaca(
            isi: Warna.isiKacaTahan,
            padding: const EdgeInsets.all(Jarak.tepi),
            child: SizedBox(
              width: double.infinity,
              child: Text(catatan, style: Huruf.catatan),
            ),
          ),
        );
}
