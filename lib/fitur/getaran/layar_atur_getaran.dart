import 'package:flutter/material.dart';

import '../../bersama/kaca/kaca.dart';
import '../../bersama/komponen/baris_informasi.dart';
import '../../bersama/komponen/kabarkan.dart';
import '../../bersama/komponen/kerangka_layar.dart';
import '../../bersama/komponen/pengatur_tingkat.dart';
import '../../bersama/komponen/tombol_utama.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/jembatan.dart';
import '../../jembatan/model.dart';
import 'garis_waktu_getar.dart';
import 'kendali_getaran.dart';
import 'pengubah_tambahan.dart';

/// Mengatur getaran satu nada sambil merasakannya. Hasilnya pengaturan, atau kosong bila batal.
class LayarAturGetaran extends StatefulWidget {
  const LayarAturGetaran({
    required this.jembatan,
    required this.nada,
    required this.awal,
    super.key,
  });

  final Jembatan jembatan;
  final Nada nada;
  final PengaturanGetar awal;

  @override
  State<LayarAturGetaran> createState() => _LayarAturGetaranState();
}

class _LayarAturGetaranState extends State<LayarAturGetaran> {
  static const _tingkatKerapatan = 5;
  static const _tingkatKekuatan = 3;

  late final _kendali = KendaliGetaran(
    widget.jembatan,
    widget.nada,
    widget.awal,
  );
  late final AppLifecycleListener _siklus;

  @override
  void initState() {
    super.initState();
    // Kotlin menghentikan suara saat aplikasi ditinggal, jadi tombolnya harus ikut.
    _siklus = AppLifecycleListener(onHide: _kendali.berhenti);
    _kendali.susun();
  }

  @override
  void dispose() {
    _siklus.dispose();
    _kendali.dispose();
    super.dispose();
  }

  void _gantiTambahan(List<TambahanGetar> tambahan) =>
      _kendali.ubah(_kendali.pengaturan.salin(tambahan: tambahan));

  void _tambah(int letakMs) {
    final ada = _kendali.pengaturan.tambahan;
    if (ada.length >= PengaturanGetar.tambahanMaksimum) {
      kabarkan(context, Teks.tambahanPenuh);
      return;
    }
    final mulaiMs = letakMs ~/ langkahMulaiMs * langkahMulaiMs;
    _gantiTambahan([...ada, TambahanGetar(mulaiMs: mulaiMs)]);
    _ubahTambahan(ada.length);
  }

  void _ubahTambahan(int urutan) => bukaPengubahTambahan(
    context,
    awal: _kendali.pengaturan.tambahan[urutan],
    putaranMs: widget.nada.putaranMs,
    saatBerubah: (baru) =>
        _gantiTambahan([..._kendali.pengaturan.tambahan]..[urutan] = baru),
    saatDihapus: () =>
        _gantiTambahan([..._kendali.pengaturan.tambahan]..removeAt(urutan)),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _kendali,
    builder: (context, _) => KerangkaLayar(
      judul: widget.nada.nama,
      pendamping: TombolBundar(
        ikon: _kendali.berbunyi ? Icons.stop_rounded : Icons.play_arrow_rounded,
        nama: _kendali.berbunyi ? Teks.berhenti : Teks.coba,
        saatDitekan: _kendali.cobaAtauBerhenti,
      ),
      isi: ListView(
        padding: const EdgeInsets.symmetric(horizontal: Jarak.sedang),
        children: [
          Kaca(
            padding: const EdgeInsets.all(Jarak.sedang),
            child: _garisWaktu(),
          ),
          Padding(
            padding: const EdgeInsets.all(Jarak.sedang),
            child: Text(_penjelasan(), style: Huruf.keterangan),
          ),
          Kaca(
            padding: const EdgeInsets.fromLTRB(
              Jarak.tepi,
              Jarak.tepi,
              Jarak.tepi,
              Jarak.kecil,
            ),
            child: _pengatur(),
          ),
          const SizedBox(height: Jarak.sedang),
          if (_kendali.pengaturan.tambahan.isNotEmpty)
            Kaca(child: _daftarTambahan()),
          const SizedBox(height: Jarak.raksasa),
        ],
      ),
      tombol: TombolUtama(
        teks: Teks.pakaiGetaran,
        saatDitekan: () => Navigator.of(context).pop(_kendali.pengaturan),
      ),
    ),
  );

  Widget _garisWaktu() => GarisWaktuGetar(
    hentakan: switch (_kendali.keadaan) {
      GetaranSiap(:final hentakan) => hentakan,
      _ => const [],
    },
    tambahan: _kendali.pengaturan.tambahan,
    putaranMs: widget.nada.putaranMs,
    berbunyi: _kendali.berbunyi,
    saatDiketuk: _tambah,
  );

  String _penjelasan() => switch (_kendali.keadaan) {
    GetaranMemuat() => '',
    GetaranGagal(:final kode) => Teks.kesalahan(kode),
    final GetaranSiap siap =>
      '${Teks.rasaGetaran(siap.porsiGetar(widget.nada.putaranMs), siap.terpanjangMs)}\n'
          '${widget.nada.id == idNadaBergilir ? Teks.contohHariIni : Teks.petunjukTambah}',
  };

  Widget _pengatur() {
    final kini = _kendali.pengaturan;
    return Column(
      spacing: Jarak.kecil,
      children: [
        PengaturTingkat(
          judul: Teks.kerapatan,
          teks: (tingkat) => Teks.namaKerapatan(tingkat + 1),
          nilai: kini.kerapatan - 1,
          paling: _tingkatKerapatan - 1,
          saatBerubah: (baru) => _kendali.ubah(kini.salin(kerapatan: baru + 1)),
        ),
        PengaturTingkat(
          judul: Teks.kekuatan,
          teks: (tingkat) => Teks.namaKekuatan(tingkat + 1),
          nilai: kini.kekuatan - 1,
          paling: _tingkatKekuatan - 1,
          saatBerubah: (baru) => _kendali.ubah(kini.salin(kekuatan: baru + 1)),
        ),
      ],
    );
  }

  Widget _daftarTambahan() => Column(
    children: [
      for (final (urutan, satu) in _kendali.pengaturan.tambahan.indexed) ...[
        if (urutan > 0) const GarisPemisah(),
        BarisInformasi(
          judul: '${Teks.mulaiPada} ${Teks.detik(satu.mulaiMs)}',
          keterangan:
              '${Teks.lamaGetar} ${Teks.detik(satu.durasiMs)}, '
              '${Teks.ulangTiap(satu.ulangTiapMs).toLowerCase()}',
          akhir: const Icon(Icons.tune_rounded, color: Warna.aksen),
          saatDiketuk: () => _ubahTambahan(urutan),
        ),
      ],
    ],
  );
}
