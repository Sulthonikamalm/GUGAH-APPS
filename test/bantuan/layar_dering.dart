import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/aplikasi.dart';
import 'package:gugah/bersama/komponen/angka_cair.dart';
import 'package:gugah/jembatan/jembatan.dart';

import 'jembatan_tiruan.dart';

/// Membuka aplikasi di layar seukuran Redmi Note 11.
Future<JembatanTiruan> bukaAplikasi(WidgetTester penguji) async {
  penguji.view
    ..physicalSize = const Size(1080, 2400)
    ..devicePixelRatio = 2.75;
  addTearDown(penguji.view.reset);
  final tiruan = JembatanTiruan();
  await penguji.pumpWidget(AplikasiGugah(jembatan: Jembatan()));
  await penguji.pumpAndSettle();
  return tiruan;
}

/// Jam di layar dering terus berdetak, jadi pumpAndSettle tidak pernah selesai di sana.
Future<void> tungguDering(WidgetTester penguji) async {
  await penguji.pump(); // Kabar dari Kotlin sampai.
  await penguji.pump(); // Layarnya dibuka.
  await penguji.pump(const Duration(milliseconds: 700));
}

Finder angka(String teks) => find.byWidgetPredicate(
  (widget) => widget is AngkaCair && widget.teks == teks,
);
