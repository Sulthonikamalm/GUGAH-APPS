import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/aplikasi.dart';
import 'package:gugah/bersama/teks.dart';
import 'package:gugah/jembatan/jembatan.dart';
import 'package:gugah/jembatan/model.dart';

import 'bantuan/jembatan_tiruan.dart';

void main() {
  late JembatanTiruan tiruan;

  Future<void> buka(WidgetTester penguji) async {
    // Ukuran layar Redmi Note 11.
    penguji.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.75;
    addTearDown(penguji.view.reset);
    tiruan = JembatanTiruan();
    await penguji.pumpWidget(AplikasiGugah(jembatan: Jembatan()));
    await penguji.pumpAndSettle();
  }

  testWidgets('daftar menampilkan jam, hari, dan nada', (penguji) async {
    await buka(penguji);
    expect(find.text('05.00'), findsOneWidget);
    expect(find.text('Hari kerja'), findsOneWidget);
    expect(find.text('Kuliah pagi · Gugah'), findsOneWidget);
    expect(find.text(Teks.peringatanKesiapan), findsNothing);
  });

  testWidgets('sakelar mengirim perubahan ke Kotlin', (penguji) async {
    await buka(penguji);
    await penguji.tap(find.byType(Switch).first);
    await penguji.pumpAndSettle();
    expect(tiruan.isiTerakhir('simpanAlarm')['aktif'], false);
  });

  testWidgets('penolakan sakelar ditampilkan ke pemilik', (penguji) async {
    await buka(penguji);
    tiruan.jawaban['simpanAlarm'] = KodeKesalahan.syaratBelumTerpenuhi;
    await penguji.tap(find.byType(Switch).last);
    await penguji.pump();
    await penguji.pump();
    expect(
      find.text(Teks.kesalahan(KodeKesalahan.syaratBelumTerpenuhi)),
      findsOneWidget,
    );
  });

  testWidgets('alarm baru tersimpan dengan hari dan nada pilihan', (
    penguji,
  ) async {
    await buka(penguji);
    await penguji.tap(find.text(Teks.tambahAlarm));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text('Rab'));
    await penguji.pump();
    await penguji.tap(find.text('Sen'));
    await penguji.tap(find.text('Gugah'));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text('Lagu saya'));
    await penguji.pumpAndSettle();
    expect(tiruan.dipanggil('mulaiPratinjau'), isTrue);
    await penguji.tap(find.text(Teks.pakaiNada));
    await penguji.pumpAndSettle();
    expect(tiruan.dipanggil('hentikanPratinjau'), isTrue);
    await penguji.tap(find.text(Teks.simpanAlarm));
    await penguji.pumpAndSettle();

    final isi = tiruan.isiTerakhir('simpanAlarm');
    expect(isi['id'], '');
    expect(isi['hari'], [1, 3]);
    expect(isi['idNada'], 'n1');
    expect(find.text(Teks.alarmSaya), findsOneWidget);
  });

  testWidgets('keluar dengan perubahan meminta konfirmasi', (penguji) async {
    await buka(penguji);
    await penguji.tap(find.text('05.00'));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text('Min'));
    await penguji.pump();
    await penguji.tap(find.byType(BackButton));
    await penguji.pumpAndSettle();
    expect(find.text(Teks.buangPerubahan), findsOneWidget);

    await penguji.tap(find.text(Teks.buang));
    await penguji.pumpAndSettle();
    expect(find.text(Teks.alarmSaya), findsOneWidget);
    expect(tiruan.dipanggil('simpanAlarm'), isFalse);
  });

  testWidgets('hapus alarm meminta konfirmasi', (penguji) async {
    await buka(penguji);
    await penguji.tap(find.text('05.00'));
    await penguji.pumpAndSettle();
    await penguji.tap(find.byTooltip(Teks.hapusAlarm));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text(Teks.hapus));
    await penguji.pumpAndSettle();
    expect(tiruan.dipanggil('hapusAlarm'), isTrue);
    expect(find.text(Teks.alarmSaya), findsOneWidget);
  });
}
