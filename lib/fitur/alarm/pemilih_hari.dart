import 'package:flutter/material.dart';

import '../../bersama/teks.dart';
import '../../bersama/tema.dart';

/// Tujuh hari dalam dua baris, supaya setiap bidang sentuh cukup besar.
class PemilihHari extends StatelessWidget {
  const PemilihHari({
    required this.terpilih,
    required this.saatBerubah,
    super.key,
  });

  static const _perBaris = 4;

  final List<int> terpilih;
  final ValueChanged<List<int>> saatBerubah;

  void _balik(int hari) => saatBerubah(
    terpilih.contains(hari)
        ? [
            for (final satu in terpilih)
              if (satu != hari) satu,
          ]
        : ([...terpilih, hari]..sort()),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, batas) {
      final lebar =
          (batas.maxWidth - Jarak.kecil * (_perBaris - 1)) / _perBaris;
      return Wrap(
        spacing: Jarak.kecil,
        runSpacing: Jarak.kecil,
        children: [
          for (var hari = 1; hari <= DateTime.daysPerWeek; hari++)
            SizedBox(
              width: lebar.floorToDouble(),
              height: Jarak.bidangSentuh,
              child: _Hari(
                nama: Teks.namaHari(hari),
                terpilih: terpilih.contains(hari),
                saatDiketuk: () => _balik(hari),
              ),
            ),
        ],
      );
    },
  );
}

class _Hari extends StatelessWidget {
  const _Hari({
    required this.nama,
    required this.terpilih,
    required this.saatDiketuk,
  });

  final String nama;
  final bool terpilih;
  final VoidCallback saatDiketuk;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: terpilih,
    child: Material(
      color: terpilih ? Warna.aksen : Warna.kartu,
      borderRadius: BorderRadius.circular(Jarak.sedang),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: saatDiketuk,
        child: Center(
          child: Text(
            nama,
            style: Huruf.tombol.copyWith(
              color: terpilih ? Warna.diAtasAksen : Warna.teks,
            ),
          ),
        ),
      ),
    ),
  );
}
