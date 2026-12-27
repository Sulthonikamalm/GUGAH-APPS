import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/fitur/berdering/fokus/permainan_bola.dart';
import 'package:gugah/fitur/berdering/fokus/soal.dart';

void main() {
  const arena = Size(340, 480);
  const bingkai = 1 / 60;

  double umur(PermainanBola permainan) {
    var detik = 0.0;
    while (!permainan.maju(bingkai)) {
      detik += bingkai;
    }
    return detik;
  }

  test('bola tidak pernah keluar arena, termasuk di arena yang sempit', () {
    for (final ukuran in const [arena, Size(340, 60), Size(40, 40)]) {
      final permainan = PermainanBola(Random(1));
      for (var ke = 0; ke < 15; ke++) {
        permainan.lempar(ukuran, ke);
        do {
          final tepi = (Offset.zero & ukuran).inflate(permainan.jari + 1);
          expect(tepi.contains(permainan.letak), isTrue);
        } while (!permainan.maju(bingkai));
      }
    }
  });

  test('bola makin kecil dan waktunya makin singkat sampai bola ke-10', () {
    final permainan = PermainanBola(Random(2))..lempar(arena, 0);
    final jariAwal = permainan.jari;
    expect(umur(permainan), closeTo(4, 0.05));
    permainan.lempar(arena, 10);
    expect(permainan.jari, lessThan(jariAwal));
    expect(umur(permainan), closeTo(2.6, 0.05));
    permainan.lempar(arena, 30);
    expect(umur(permainan), closeTo(2.6, 0.05));
  });

  test('bola terus berpindah dan bola baru muncul jauh dari yang lama', () {
    final permainan = PermainanBola(Random(3))..lempar(arena, 5);
    final awal = permainan.letak;
    for (var i = 0; i < 30; i++) {
      permainan.maju(bingkai);
    }
    expect((permainan.letak - awal).distance, greaterThan(40));
    final lama = permainan.letak;
    permainan.lempar(arena, 6);
    expect((permainan.letak - lama).distance, greaterThan(100));
  });

  test('ketukan harus tepat, dan tebasan dihitung bila melewati bola', () {
    final permainan = PermainanBola(Random(4))..lempar(arena, 0);
    final (pusat, jari) = (permainan.letak, permainan.jari);
    final dekat = pusat + Offset(jari, 0);
    final jauh = pusat + Offset(jari + 20, 0);
    expect(permainan.kena(dekat, dekat), isTrue);
    expect(permainan.kena(jauh, jauh), isFalse);
    expect(permainan.kena(jauh, pusat - Offset(jari + 20, 0)), isTrue);
    expect(permainan.kena(jauh, jauh + const Offset(80, 0)), isFalse);
  });

  test('setiap soal punya jawaban positif yang benar', () {
    final acak = Random(5);
    final operasi = <String>{};
    for (var i = 0; i < 500; i++) {
      final soal = Soal.acak(acak);
      operasi.add(soal.operasi);
      final hasil = switch (soal.operasi) {
        '+' => soal.kiri + soal.kanan,
        '−' => soal.kiri - soal.kanan,
        _ => soal.kiri * soal.kanan,
      };
      expect(soal.jawaban, hasil);
      expect(soal.jawaban, inInclusiveRange(1, 999));
    }
    expect(operasi, {'+', '−', '×'});
  });
}
