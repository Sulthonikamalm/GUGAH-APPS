import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/aplikasi.dart';
import 'package:gugah/bersama/komponen/angka_cair.dart';
import 'package:gugah/bersama/komponen/tombol_tahan.dart';
import 'package:gugah/bersama/teks.dart';
import 'package:gugah/jembatan/jembatan.dart';
import 'package:gugah/jembatan/model.dart';

import 'bantuan/jembatan_tiruan.dart';

void main() {
  late JembatanTiruan tiruan;

  // Jam di layar terus berdetak, jadi pumpAndSettle tidak pernah selesai di sini.
  Future<void> tunggu(WidgetTester penguji) async {
    await penguji.pump(); // Kabar dari Kotlin sampai.
    await penguji.pump(); // Layarnya dibuka.
    await penguji.pump(const Duration(milliseconds: 700));
  }

  Future<void> buka(WidgetTester penguji) async {
    penguji.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.75;
    addTearDown(penguji.view.reset);
    tiruan = JembatanTiruan();
    await penguji.pumpWidget(AplikasiGugah(jembatan: Jembatan()));
    await penguji.pumpAndSettle();
  }

  Finder angka(String teks) => find.byWidgetPredicate(
    (widget) => widget is AngkaCair && widget.teks == teks,
  );

  Future<TestGesture> tahan(WidgetTester penguji, Duration lama) async {
    final jari = await penguji.startGesture(
      penguji.getCenter(find.byType(TombolTahan)),
    );
    await penguji.pump();
    await penguji.pump(lama);
    return jari;
  }

  testWidgets('goyangan, langkah, dan catatan tampil bergantian', (
    penguji,
  ) async {
    await buka(penguji);
    tiruan.siarkanDering(
      'GOYANG',
      hitungan: 7,
      target: 20,
      catatan: 'Ujian jam 8!',
    );
    await tunggu(penguji);
    expect(find.text(Teks.goyangkan), findsOne);
    expect(angka('7'), findsOne);
    expect(find.text('Ujian jam 8!'), findsOne);

    tiruan.siarkanDering('LANGKAH', hitungan: 12, target: 30);
    await tunggu(penguji);
    expect(find.text(Teks.jalanSekarang), findsOne);
    expect(find.text(Teks.dariLangkah(30)), findsOne);
    expect(angka('12'), findsOne);
  });

  testWidgets('jeda cek tidak menyediakan tombol apa pun', (penguji) async {
    await buka(penguji);
    tiruan.siarkanDering('JEDA_CEK', sisaDetik: 300);
    await tunggu(penguji);
    expect(find.text(Teks.tetapBangun), findsOne);
    expect(find.byType(TombolTahan), findsNothing);
  });

  testWidgets('cek ulang dijawab dengan menahan 3 detik', (penguji) async {
    await buka(penguji);
    tiruan.siarkanDering('CEK_ULANG', sisaDetik: 60);
    await tunggu(penguji);
    expect(find.text(Teks.masihBangun), findsOne);

    final pertama = await tahan(penguji, const Duration(seconds: 2));
    await pertama.up();
    await penguji.pump(const Duration(seconds: 2));
    expect(tiruan.dipanggil('jawabCekUlang'), isFalse);

    final kedua = await tahan(penguji, const Duration(milliseconds: 3100));
    expect(tiruan.dipanggil('jawabCekUlang'), isTrue);
    await kedua.up();
  });

  testWidgets('sesi selesai mengembalikan layar utama', (penguji) async {
    await buka(penguji);
    tiruan.siarkanDering('GOYANG', target: 20);
    await tunggu(penguji);
    tiruan.siarkanDering(null);
    await tunggu(penguji);
    expect(find.text(Teks.goyangkan), findsNothing);
    expect(find.text(Teks.alarmBaru), findsOne);
  });

  testWidgets('tombol kembali tidak menutup layar', (penguji) async {
    await buka(penguji);
    tiruan.siarkanDering('GOYANG', target: 20);
    await tunggu(penguji);
    await penguji.binding.handlePopRoute();
    await tunggu(penguji);
    expect(find.text(Teks.goyangkan), findsOne);
  });

  testWidgets('jalan darurat butuh 60 detik tanpa lepas', (penguji) async {
    await buka(penguji);
    tiruan.siarkanDering('GOYANG', target: 20);
    await tunggu(penguji);

    final pertama = await tahan(penguji, const Duration(seconds: 59));
    await pertama.up();
    await penguji.pump(const Duration(seconds: 5));
    expect(tiruan.dipanggil('pakaiJalanDarurat'), isFalse);

    final kedua = await tahan(penguji, const Duration(seconds: 59));
    expect(tiruan.dipanggil('pakaiJalanDarurat'), isFalse);
    await penguji.pump(const Duration(seconds: 2));
    expect(tiruan.dipanggil('pakaiJalanDarurat'), isTrue);
    await kedua.up();
  });

  testWidgets('hapus animasi di HP tidak mempersingkat jalan darurat', (
    penguji,
  ) async {
    penguji.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(penguji.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await buka(penguji);
    tiruan.siarkanDering('LANGKAH', target: 30);
    await tunggu(penguji);
    final jari = await tahan(penguji, const Duration(seconds: 30));
    expect(tiruan.dipanggil('pakaiJalanDarurat'), isFalse);
    await jari.up();
  });

  testWidgets('penolakan jalan darurat ditampilkan', (penguji) async {
    await buka(penguji);
    tiruan.jawaban['pakaiJalanDarurat'] = KodeKesalahan.tahapTidakSesuai;
    tiruan.siarkanDering('GOYANG', target: 20);
    await tunggu(penguji);
    final jari = await tahan(penguji, const Duration(seconds: 61));
    await penguji.pump();
    expect(find.text(Teks.kesalahan(KodeKesalahan.tahapTidakSesuai)), findsOne);
    await jari.up();
  });

  testWidgets('langkah terpenuhi selagi tombol darurat ditahan', (
    penguji,
  ) async {
    await buka(penguji);
    tiruan.siarkanDering('LANGKAH', hitungan: 29, target: 30);
    await tunggu(penguji);
    final jari = await tahan(penguji, const Duration(seconds: 20));
    expect(find.text(Teks.detikLagi), findsOne);

    tiruan.siarkanDering('JEDA_CEK', sisaDetik: 300);
    await tunggu(penguji);
    expect(find.text(Teks.detikLagi), findsNothing);
    expect(find.text(Teks.tetapBangun), findsOne);
    await jari.up();
  });

  testWidgets('waktu menjawab habis selagi tombol jawab ditahan', (
    penguji,
  ) async {
    await buka(penguji);
    tiruan.siarkanDering('CEK_ULANG', sisaDetik: 60);
    await tunggu(penguji);
    final jari = await tahan(penguji, const Duration(seconds: 2));

    tiruan.siarkanDering('GOYANG', target: 20);
    await tunggu(penguji);
    expect(find.text(Teks.goyangkan), findsOne);
    await jari.up();
  });
}
