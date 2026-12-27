import 'package:flutter/material.dart';

import '../tema.dart';

/// Kolom tulis tanpa bingkai, untuk diletakkan di dalam kaca.
class KolomTulis extends StatelessWidget {
  const KolomTulis({
    required this.isi,
    required this.contoh,
    required this.panjangMaksimum,
    required this.saatBerubah,
    this.baris = 1,
    super.key,
  });

  final TextEditingController isi;
  final String contoh;
  final int panjangMaksimum;
  final VoidCallback saatBerubah;

  /// Lebih dari satu berarti kolomnya memanjang mengikuti isi.
  final int baris;

  @override
  Widget build(BuildContext context) => TextField(
    controller: isi,
    style: Huruf.judul,
    minLines: baris,
    maxLines: baris == 1 ? 1 : null,
    maxLength: panjangMaksimum,
    textCapitalization: TextCapitalization.sentences,
    onChanged: (_) => saatBerubah(),
    decoration: InputDecoration(
      hintText: contoh,
      hintMaxLines: baris,
      hintStyle: Huruf.keterangan,
      counterText: '',
      border: InputBorder.none,
      contentPadding: const EdgeInsets.all(Jarak.tepi),
    ),
  );
}
