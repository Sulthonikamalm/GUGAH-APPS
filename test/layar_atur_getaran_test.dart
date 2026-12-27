import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/aplikasi.dart';
import 'package:gugah/bersama/komponen/angka_cair.dart';
import 'package:gugah/bersama/komponen/pengatur_tingkat.dart';
import 'package:gugah/bersama/teks.dart';
import 'package:gugah/fitur/getaran/garis_waktu_getar.dart';
import 'package:gugah/jembatan/jembatan.dart';
import 'package:gugah/jembatan/model.dart';

import 'bantuan/jembatan_tiruan.dart';

void main() {
  late JembatanTiruan tiruan;

  Future<void> buka(WidgetTester penguji) async {
    penguji.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.75;
    addTearDown(penguji.view.reset);
    tiruan = JembatanTiruan();
    await penguji.pumpWidget(AplikasiGugah(jembatan: Jembatan()));
    await penguji.pumpAndSettle();
    await penguji.tap(
      find.byWidgetPredicate(
        (widget) => widget is AngkaCair && widget.teks == '05.00',
      ),
    );
    await penguji.pumpAndSettle();
    // Alarm contoh membawa dua getaran tambahan.
    await penguji.tap(find.text(Teks.getaran));
    await penguji.pumpAndSettle();
  }

  Finder pengatur(String judul) => find.byWidgetPredicate(
    (widget) => widget is PengaturTingkat && widget.judul == judul,
  );

  Json pengaturanTerkirim() =>
      tiruan.isiTerakhir('susunPola')['pengaturan'] as Json;

  testWidgets('kerapatan yang digeser menyusun ulang pola', (penguji) async {
    await buka(penguji);
    expect(find.text('Rapat'), findsOne);
    final letak = penguji.getRect(pengatur(Teks.kerapatan));
    await penguji.tapAt(Offset(letak.left + 16, letak.bottom - 28));
    await penguji.pumpAndSettle();
    expect(find.text('Jarang'), findsOne);
    expect(pengaturanTerkirim()['kerapatan'], 1);
  });

  testWidgets('ketuk garis waktu menambah getaran pada detik itu', (
    penguji,
  ) async {
    await buka(penguji);
    final garis = penguji.getRect(find.byType(GarisWaktuGetar));
    await penguji.tapAt(Offset(garis.left + garis.width / 2, garis.center.dy));
    await penguji.pumpAndSettle();
    expect(find.text(Teks.selesai), findsOne);

    final tambahan = pengaturanTerkirim()['tambahan'] as List;
    expect(tambahan, hasLength(3));
    expect((tambahan.last as Json)['mulaiMs'], closeTo(4000, 100));

    await penguji.tap(find.text(Teks.hapus));
    await penguji.pumpAndSettle();
    expect(pengaturanTerkirim()['tambahan'], hasLength(2));
  });

  testWidgets('pengaturan yang dipakai ikut tersimpan di alarm', (
    penguji,
  ) async {
    await buka(penguji);
    final letak = penguji.getRect(pengatur(Teks.kekuatan));
    await penguji.tapAt(Offset(letak.left + 16, letak.bottom - 28));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text(Teks.pakaiGetaran));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text(Teks.simpanAlarm));
    await penguji.pumpAndSettle();
    final getar = tiruan.isiTerakhir('simpanAlarm')['pengaturanGetar'] as Json;
    expect(getar['kekuatan'], 1);
    expect(getar['tambahan'], hasLength(2));
  });

  testWidgets('penanda bergerak selama nada dicoba', (penguji) async {
    await buka(penguji);
    await penguji.tap(find.bySemanticsLabel(Teks.coba));
    await penguji.pump();
    await penguji.pump(const Duration(seconds: 1));
    expect(tiruan.dipanggil('mulaiPratinjau'), isTrue);
    expect(penguji.hasRunningAnimations, isTrue);
    await penguji.tap(find.bySemanticsLabel(Teks.berhenti));
    await penguji.pumpAndSettle();
    expect(tiruan.panggilanMasuk.last.method, 'hentikanPratinjau');
  });

  testWidgets('meninggalkan aplikasi mengembalikan tombol coba', (
    penguji,
  ) async {
    await buka(penguji);
    await penguji.tap(find.bySemanticsLabel(Teks.coba));
    await penguji.pump(const Duration(milliseconds: 500));
    await tinggalkanSebentar(penguji);
    expect(find.bySemanticsLabel(Teks.coba), findsOne);
    expect(tiruan.dipanggil('hentikanPratinjau'), isTrue);
  });
}
