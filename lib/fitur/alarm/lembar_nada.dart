import 'package:flutter/material.dart';

import '../../bersama/komponen/baris_informasi.dart';
import '../../bersama/komponen/tombol_utama.dart';
import '../../bersama/teks.dart';
import '../../bersama/tema.dart';
import '../../jembatan/model.dart';
import 'kendali_alarm.dart';

/// Membuka daftar nada. Hasilnya id nada yang dipakai, atau kosong saat dibatalkan.
Future<String?> bukaLembarNada(
  BuildContext context, {
  required KendaliAlarm kendali,
  required String idTerpilih,
}) async {
  final idNada = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _LembarNada(kendali: kendali, idAwal: idTerpilih),
  );
  await kendali.berhentiMendengarkan();
  return idNada;
}

class _LembarNada extends StatefulWidget {
  const _LembarNada({required this.kendali, required this.idAwal});

  final KendaliAlarm kendali;
  final String idAwal;

  @override
  State<_LembarNada> createState() => _LembarNadaState();
}

class _LembarNadaState extends State<_LembarNada> {
  late String _idTerpilih = widget.idAwal;
  String? _idBerbunyi;
  KodeKesalahan? _kesalahan;

  Future<void> _ketuk(Nada nada) async {
    final berhenti = _idBerbunyi == nada.id;
    setState(() {
      _idTerpilih = nada.id;
      _idBerbunyi = berhenti ? null : nada.id;
    });
    final kesalahan = berhenti
        ? await widget.kendali.berhentiMendengarkan()
        : await widget.kendali.dengarkan(nada.id);
    if (mounted) setState(() => _kesalahan = kesalahan);
  }

  Future<void> _ambilDariHp() async {
    await widget.kendali.berhentiMendengarkan();
    final (nada, kesalahan) = await widget.kendali.pilihNada();
    if (!mounted) return;
    setState(() {
      _idBerbunyi = null;
      _kesalahan = kesalahan;
    });
    if (nada != null) await _ketuk(nada);
  }

  @override
  Widget build(BuildContext context) {
    final kesalahan = _kesalahan;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Jarak.sedang),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ListenableBuilder(
              listenable: widget.kendali,
              builder: (context, _) => _daftar(),
            ),
          ),
          if (kesalahan != null)
            Padding(
              padding: const EdgeInsets.all(Jarak.kecil),
              child: Text(Teks.kesalahan(kesalahan), style: Huruf.isi),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Jarak.sedang),
            child: TombolUtama(
              teks: Teks.pakaiNada,
              saatDitekan: () => Navigator.of(context).pop(_idTerpilih),
            ),
          ),
        ],
      ),
    );
  }

  Widget _daftar() {
    final keadaan = widget.kendali.keadaan;
    final semua = keadaan is AlarmSiap ? keadaan.daftarNada : const <Nada>[];
    return ListView(
      shrinkWrap: true,
      children: [
        const _Judul(Teks.nadaBawaan),
        for (final nada in semua)
          if (nada.bawaan) _baris(nada),
        const _Judul(Teks.nadaPilihan),
        for (final nada in semua)
          if (!nada.bawaan) _baris(nada),
        BarisInformasi(
          ikon: Icons.library_music_outlined,
          judul: Teks.ambilDariHp,
          ikonAkhir: Icons.add,
          saatDiketuk: _ambilDariHp,
        ),
      ],
    );
  }

  Widget _baris(Nada nada) => BarisInformasi(
    key: ValueKey(nada.id),
    ikon: _idBerbunyi == nada.id
        ? Icons.stop_circle_outlined
        : Icons.play_circle_outline,
    judul: nada.nama,
    terpilih: _idTerpilih == nada.id,
    ikonAkhir: _idTerpilih == nada.id ? Icons.check : null,
    saatDiketuk: () => _ketuk(nada),
  );
}

class _Judul extends StatelessWidget {
  const _Judul(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Jarak.kecil,
      Jarak.sedang,
      Jarak.kecil,
      Jarak.kecil,
    ),
    child: Text(teks, style: Huruf.keterangan),
  );
}
