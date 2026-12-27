import 'package:flutter/material.dart';

import '../../../bersama/teks.dart';
import '../../../bersama/tema.dart';
import '../../../jembatan/model.dart';
import 'hitung_cepat.dart';
import 'kejar_bola.dart';

/// Tantangan yang dikerjakan dengan jari. Kotlin yang menghitung kemajuannya.
class TantanganFokus extends StatefulWidget {
  const TantanganFokus({
    required this.keadaan,
    required this.saatSelesai,
    super.key,
  });

  final KeadaanDering keadaan;
  final ValueChanged<bool> saatSelesai;

  @override
  State<TantanganFokus> createState() => _TantanganFokusState();
}

class _TantanganFokusState extends State<TantanganFokus> {
  /// Hitungan yang mundur berarti pemilik salah atau berhenti merespons.
  bool _diulang = false;

  @override
  void didUpdateWidget(TantanganFokus lama) {
    super.didUpdateWidget(lama);
    final selisih = widget.keadaan.hitungan - lama.keadaan.hitungan;
    if (selisih != 0) _diulang = selisih < 0;
  }

  @override
  Widget build(BuildContext context) {
    final KeadaanDering(:tahap, :hitungan, :target) = widget.keadaan;
    final bola = tahap == Tahap.bola;
    return Column(
      children: [
        Text(
          bola ? Teks.kejarBola : Teks.jawabSoal,
          textAlign: TextAlign.center,
          style: Huruf.pernyataan,
        ),
        const SizedBox(height: Jarak.kecil),
        _diulang
            ? Text(Teks.ulangDariNol, style: Huruf.nilai)
            : Text(Teks.kemajuan(hitungan, tahap, target), style: Huruf.isi),
        const SizedBox(height: Jarak.sedang),
        Expanded(
          child: bola
              ? KejarBola(hitungan: hitungan, saatSelesai: widget.saatSelesai)
              : HitungCepat(saatSelesai: widget.saatSelesai),
        ),
        const SizedBox(height: Jarak.sedang),
      ],
    );
  }
}
