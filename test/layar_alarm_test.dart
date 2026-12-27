import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/aplikasi.dart';
import 'package:gugah/bersama/kaca/langit.dart';
import 'package:gugah/bersama/komponen/angka_cair.dart';
import 'package:gugah/bersama/komponen/pengatur_tingkat.dart';
import 'package:gugah/bersama/komponen/sakelar_cair.dart';
import 'package:gugah/bersama/teks.dart';
import 'package:gugah/fitur/alarm/alarm_berikutnya.dart';
import 'package:gugah/fitur/alarm/gelombang_bunyi.dart';
import 'package:gugah/jembatan/jembatan.dart';
import 'package:gugah/jembatan/model.dart';

import 'bantuan/jembatan_tiruan.dart';

void main() {
  late JembatanTiruan tiruan;

  Finder angka(String teks) => find.byWidgetPredicate(
    (widget) => widget is AngkaCair && widget.teks == teks,
  );

  Future<void> buka(
    WidgetTester penguji, {
    Map<String, Object?> jawaban = const {},
  }) async {
    // Ukuran layar Redmi Note 11.
    penguji.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.75;
    addTearDown(penguji.view.reset);
    tiruan = JembatanTiruan()..jawaban.addAll(jawaban);
    await penguji.pumpWidget(AplikasiGugah(jembatan: Jembatan()));
    await penguji.pumpAndSettle();
  }

  testWidgets('alarm berikutnya menjadi pusat, sisanya di daftar', (
    penguji,
  ) async {
    await buka(
      penguji,
      jawaban: {
        'ambilJadwalBerikutnya': jsonEncode({
          'idAlarm': 'a1',
          'waktuBunyi': DateTime.now()
              .add(const Duration(hours: 7, minutes: 12))
              .millisecondsSinceEpoch,
        }),
      },
    );
    final pusat = find.byType(AlarmBerikutnya);
    expect(find.descendant(of: pusat, matching: angka('05.00')), findsOne);
    expect(find.textContaining('7 jam 12 menit lagi'), findsOne);
    expect(find.text('Kuliah pagi  ·  Sen–Jum  ·  Gugah'), findsOne);
    expect(angka('05.00'), findsOne);
    expect(angka('23.59'), findsOne);
  });

  testWidgets('tanpa alarm aktif, pemilik diberi tahu', (penguji) async {
    await buka(penguji, jawaban: {'ambilSemuaAlarm': '[]'});
    expect(find.text(Teks.tanpaAlarm), findsOne);
  });

  testWidgets('syarat yang kurang membuka pengaturan yang tepat', (
    penguji,
  ) async {
    await buka(
      penguji,
      jawaban: {'periksaKesiapan': jsonEncode(contohData['hasilPeriksa'])},
    );
    await penguji.tap(find.text(Teks.namaSyarat(JenisSyarat.baterai)));
    expect(tiruan.panggilanMasuk.last.method, 'bukaPengaturan');
    expect(tiruan.panggilanMasuk.last.arguments, 'BATERAI');
  });

  testWidgets('sakelar mengirim perubahan ke Kotlin', (penguji) async {
    await buka(penguji);
    await penguji.tap(find.byType(SakelarCair).first);
    await penguji.pumpAndSettle();
    expect(tiruan.isiTerakhir('simpanAlarm')['aktif'], false);
  });

  testWidgets('penolakan sakelar ditampilkan ke pemilik', (penguji) async {
    await buka(
      penguji,
      jawaban: {'simpanAlarm': KodeKesalahan.syaratBelumTerpenuhi},
    );
    await penguji.tap(find.byType(SakelarCair).last);
    await penguji.pump();
    await penguji.pump();
    expect(
      find.text(Teks.kesalahan(KodeKesalahan.syaratBelumTerpenuhi)),
      findsOne,
    );
  });

  testWidgets('alarm baru tersimpan dengan hari dan nada pilihan', (
    penguji,
  ) async {
    await buka(penguji);
    await penguji.tap(find.text(Teks.alarmBaru));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text('Rab'));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text('Sen'));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text(Teks.nada));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text('Lagu saya'));
    await penguji.pump(const Duration(milliseconds: 300));
    expect(tiruan.dipanggil('mulaiPratinjau'), isTrue);
    await penguji.tap(find.text(Teks.pakaiNada));
    await penguji.pumpAndSettle();
    expect(tiruan.dipanggil('hentikanPratinjau'), isTrue);
    await penguji.enterText(find.byType(TextField).last, 'Bangun, presentasi!');
    await penguji.tap(find.text(Teks.simpanAlarm));
    await penguji.pumpAndSettle();

    final isi = tiruan.isiTerakhir('simpanAlarm');
    expect(isi['id'], '');
    expect(isi['catatan'], 'Bangun, presentasi!');
    expect(isi['hari'], [1, 3]);
    expect(isi['idNada'], 'n1');
    expect(find.text(Teks.alarmBaru), findsOne);
  });

  testWidgets('alarm baru memakai nada yang berganti tiap hari', (
    penguji,
  ) async {
    await buka(penguji);
    await penguji.tap(find.text(Teks.alarmBaru));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text(Teks.simpanAlarm));
    await penguji.pumpAndSettle();
    expect(tiruan.isiTerakhir('simpanAlarm')['idNada'], idNadaBergilir);
  });

  testWidgets('tantangan bisa diperberat tetapi tidak diperingan', (
    penguji,
  ) async {
    await buka(penguji);
    await penguji.tap(angka('05.00'));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text(Teks.tantangan));
    await penguji.pumpAndSettle();

    final goyangan = penguji.getRect(find.byType(PengaturTingkat).first);
    await penguji.tapAt(Offset(goyangan.left, goyangan.bottom - 28));
    await penguji.pumpAndSettle();
    expect(find.text('20 goyangan'), findsOne);
    await penguji.tapAt(Offset(goyangan.right - 4, goyangan.bottom - 28));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text(Teks.selesai));
    await penguji.pumpAndSettle();
    expect(find.text('60 goyangan, lalu 30 langkah'), findsOne);
  });

  testWidgets('tantangan bisa dipilih, dan yang terakhir tidak bisa mati', (
    penguji,
  ) async {
    await buka(penguji);
    await penguji.tap(angka('05.00'));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text(Teks.tantangan));
    await penguji.pumpAndSettle();

    Future<void> alihkan(Tahap tahap) async {
      final baris = Tahap.tantangan.indexOf(tahap);
      final panel = find.ancestor(
        of: find.text(Teks.penjelasanTantangan),
        matching: find.byType(Column),
      );
      final sakelar = find.descendant(
        of: panel.first,
        matching: find.byType(SakelarCair),
      );
      await penguji.tap(sakelar.at(baris));
      await penguji.pumpAndSettle();
    }

    await alihkan(Tahap.bola);
    expect(find.text('10 bola'), findsOne);
    expect(find.text(Teks.penjelasanFokus), findsOne);
    await alihkan(Tahap.goyang);
    await alihkan(Tahap.langkah);
    await alihkan(Tahap.bola);
    await penguji.tap(find.text(Teks.selesai));
    await penguji.pumpAndSettle();
    expect(find.text('10 bola'), findsOne);

    await penguji.tap(find.text(Teks.simpanAlarm));
    await penguji.pumpAndSettle();
    expect(tiruan.isiTerakhir('simpanAlarm')['tantangan'], {'BOLA': 10});
  });

  testWidgets('keluar dengan perubahan meminta konfirmasi', (penguji) async {
    await buka(penguji);
    await penguji.tap(angka('05.00'));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text('Min'));
    await penguji.pumpAndSettle();
    await penguji.tap(find.bySemanticsLabel(Teks.kembali));
    await penguji.pumpAndSettle();
    expect(find.text(Teks.buangPerubahan), findsOne);

    await penguji.tap(find.text(Teks.buang));
    await penguji.pumpAndSettle();
    expect(find.text(Teks.alarmBaru), findsOne);
    expect(tiruan.dipanggil('simpanAlarm'), isFalse);
  });

  testWidgets('hapus alarm meminta konfirmasi', (penguji) async {
    await buka(penguji);
    await penguji.tap(angka('05.00'));
    await penguji.pumpAndSettle();
    await penguji.tap(find.bySemanticsLabel(Teks.hapusAlarm));
    await penguji.pumpAndSettle();
    expect(tiruan.dipanggil('hapusAlarm'), isFalse);
    await penguji.tap(find.text(Teks.hapus));
    await penguji.pumpAndSettle();
    expect(tiruan.dipanggil('hapusAlarm'), isTrue);
    expect(find.text(Teks.alarmBaru), findsOne);
  });

  testWidgets('huruf HP yang diperbesar tidak membuat isi meluber', (
    penguji,
  ) async {
    penguji.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(penguji.platformDispatcher.clearTextScaleFactorTestValue);
    await buka(penguji);
    await penguji.tap(angka('05.00'));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text(Teks.nada));
    await penguji.pumpAndSettle();
    expect(penguji.takeException(), isNull);
  });

  testWidgets('pesan baru langsung menggantikan pesan lama', (penguji) async {
    await buka(penguji, jawaban: {'simpanAlarm': KodeKesalahan.sesiAktif});
    await penguji.tap(find.byType(SakelarCair).last);
    await penguji.pumpAndSettle();
    tiruan.jawaban['simpanAlarm'] = KodeKesalahan.ruangPenuh;
    await penguji.tap(find.byType(SakelarCair).last);
    await penguji.pumpAndSettle();
    expect(find.text(Teks.kesalahan(KodeKesalahan.sesiAktif)), findsNothing);
    expect(find.text(Teks.kesalahan(KodeKesalahan.ruangPenuh)), findsOne);
  });

  testWidgets('gelombang bunyi berhenti saat nada ditolak atau ditinggal', (
    penguji,
  ) async {
    await buka(penguji);
    await penguji.tap(angka('05.00'));
    await penguji.pumpAndSettle();
    await penguji.tap(find.text(Teks.nada));
    await penguji.pumpAndSettle();

    await penguji.tap(find.byKey(const ValueKey('n1')));
    await penguji.pump(const Duration(milliseconds: 100));
    expect(find.byType(GelombangBunyi), findsOne);
    await tinggalkanSebentar(penguji);
    expect(find.byType(GelombangBunyi), findsNothing);

    tiruan.jawaban['mulaiPratinjau'] = KodeKesalahan.nadaTidakAda;
    await penguji.tap(find.byKey(const ValueKey('n1')));
    await penguji.pumpAndSettle();
    expect(find.byType(GelombangBunyi), findsNothing);
    expect(find.text(Teks.kesalahan(KodeKesalahan.nadaTidakAda)), findsOne);
  });

  testWidgets('langit kembali ke jam alarm setelah selesai berdering', (
    penguji,
  ) async {
    await buka(penguji);
    await penguji.tap(angka('05.00'));
    await penguji.pumpAndSettle();
    tiruan.siarkanDering('JEDA_CEK', sisaDetik: 300);
    await penguji.pump();
    await penguji.pump(const Duration(seconds: 2));
    tiruan.siarkanDering(null);
    await penguji.pumpAndSettle();
    final langit = penguji.widget<Langit>(find.byType(Langit));
    expect(langit.tinggiFajar.value, closeTo(fajarPadaJam(5, 0), 0.001));
  });
}
