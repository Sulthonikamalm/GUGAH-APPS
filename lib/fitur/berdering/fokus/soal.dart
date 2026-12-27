import 'dart:math';

import 'package:flutter/foundation.dart';

/// Hitungan singkat yang tidak bisa dijawab sambil setengah tidur.
@immutable
class Soal {
  const Soal(this.kiri, this.operasi, this.kanan, this.jawaban);

  /// Jawabannya selalu bilangan positif, jadi cukup diketik dengan angka.
  factory Soal.acak(Random acak) {
    switch (acak.nextInt(3)) {
      case 0:
        final (a, b) = (_antara(acak, 13, 79), _antara(acak, 14, 68));
        return Soal(a, '+', b, a + b);
      case 1:
        final (kecil, hasil) = (_antara(acak, 13, 48), _antara(acak, 12, 49));
        return Soal(kecil + hasil, '−', kecil, hasil);
      default:
        final (a, b) = (_antara(acak, 6, 14), _antara(acak, 3, 9));
        return Soal(a, '×', b, a * b);
    }
  }

  static int _antara(Random acak, int bawah, int atas) =>
      bawah + acak.nextInt(atas - bawah + 1);

  final int kiri;
  final String operasi;
  final int kanan;
  final int jawaban;
}
