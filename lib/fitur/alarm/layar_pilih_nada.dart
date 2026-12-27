import 'package:flutter/material.dart';

import '../../bersama/kaca/kaca.dart';
import '../../bersama/komponen/baris_informasi.dart';
import '../../bersama/komponen/kabarkan.dart';
import '../../bersama/komponen/kerangka_layar.dart';
import '../../bersama/komponen/tombol_utama.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';
import 'gelombang_bunyi.dart';
import 'kendali_alarm.dart';

/// Memilih sambil mendengar. Hasilnya id nada, atau kosong saat dibatalkan.
class LayarPilihNada extends StatefulWidget {
  const LayarPilihNada({
    required this.kendali,
    required this.idAwal,
    required this.getar,
    super.key,
  });

  final KendaliAlarm kendali;
  final String idAwal;

  /// Pengaturan getar alarm, supaya yang dicoba sama dengan yang nanti berbunyi.
  final PengaturanGetar getar;

  @override
  State<LayarPilihNada> createState() => _LayarPilihNadaState();
}

class _LayarPilihNadaState extends State<LayarPilihNada> {
  late String _idTerpilih = widget.idAwal;
  String? _idBerbunyi;

  @override
  void dispose() {
    widget.kendali.berhentiMendengarkan();
    super.dispose();
  }

  Future<void> _ketuk(Nada nada) async {
    final berhenti = _idBerbunyi == nada.id;
    setState(() {
      _idTerpilih = nada.id;
      _idBerbunyi = berhenti ? null : nada.id;
    });
    _kabarkan(
      berhenti
          ? await widget.kendali.berhentiMendengarkan()
          : await widget.kendali.dengarkan(nada.id, widget.getar),
    );
  }

  Future<void> _ambilDariHp() async {
    setState(() => _idBerbunyi = null);
    await widget.kendali.berhentiMendengarkan();
    final (nada, kesalahan) = await widget.kendali.pilihNada();
    _kabarkan(kesalahan);
    if (nada != null && mounted) await _ketuk(nada);
  }

  void _kabarkan(KodeKesalahan? kesalahan) {
    if (kesalahan != null && mounted) {
      kabarkan(context, Teks.kesalahan(kesalahan));
    }
  }

  @override
  Widget build(BuildContext context) => KerangkaLayar(
    judul: Teks.pilihNada,
    isi: ListenableBuilder(
      listenable: widget.kendali,
      builder: (context, _) => _daftar(),
    ),
    tombol: TombolUtama(
      teks: Teks.pakaiNada,
      saatDitekan: () => Navigator.of(context).pop(_idTerpilih),
    ),
  );

  Widget _daftar() {
    final keadaan = widget.kendali.keadaan;
    final semua = keadaan is AlarmSiap ? keadaan.daftarNada : const <Nada>[];
    // Yang bergilir dan lagu pemilik sendiri didahulukan.
    bool didahulukan(Nada nada) => nada.id == idNadaBergilir || !nada.bawaan;
    final pilihan = semua.where(didahulukan);
    final bawaan = semua.where((nada) => !didahulukan(nada));
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: Jarak.sedang),
      children: [
        Kaca(
          child: Column(
            children: [
              for (final nada in pilihan) ...[
                _baris(nada),
                const GarisPemisah(),
              ],
              BarisInformasi(
                judul: Teks.ambilDariHp,
                keterangan: Teks.batasLagu,
                akhir: const Icon(Icons.add_rounded, color: Warna.aksen),
                saatDiketuk: _ambilDariHp,
              ),
            ],
          ),
        ),
        const SizedBox(height: Jarak.sedang),
        Kaca(
          child: Column(
            children: [
              for (final (urutan, nada) in bawaan.indexed) ...[
                if (urutan > 0) const GarisPemisah(),
                _baris(nada),
              ],
            ],
          ),
        ),
        const SizedBox(height: Jarak.raksasa),
      ],
    );
  }

  Widget _baris(Nada nada) => BarisInformasi(
    key: ValueKey(nada.id),
    judul: nada.nama,
    keterangan: Teks.sifatNada(nada),
    terpilih: _idTerpilih == nada.id,
    akhir: _idBerbunyi == nada.id
        ? const GelombangBunyi()
        : _idTerpilih == nada.id
        ? const Icon(Icons.check_rounded, color: Warna.aksen)
        : null,
    saatDiketuk: () => _ketuk(nada),
  );
}
