import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/bersama/komponen/angka_cair.dart';
import 'package:gugah/bersama/komponen/tombol_tahan.dart';
import 'package:gugah/bersama/teks.dart';
import 'package:gugah/fitur/berdering/fokus/hitung_cepat.dart';
import 'package:gugah/fitur/berdering/fokus/kejar_bola.dart';
import 'package:gugah/fitur/berdering/fokus/permainan_bola.dart';

import 'bantuan/jembatan_tiruan.dart';
import 'bantuan/layar_dering.dart';

void main() {
  late JembatanTiruan tiruan;

  Future<void> buka(WidgetTester penguji, String tahap, int hitungan) async {
    tiruan = await bukaAplikasi(penguji);
    tiruan.siarkanDering(tahap, hitungan: hitungan, target: 10);
    await tungguDering(penguji);
  }

  List<Object?> laporan() => [
    for (final satu in tiruan.panggilanMasuk)
      if (satu.method == 'laporkanTantangan') satu.arguments,
  ];

  /// Letak bola di layar, dibaca dari pelukisnya.
  Offset letakBola(WidgetTester penguji) {
    final lukisan = find.descendant(
      of: find.byType(KejarBola),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            '${widget.painter.runtimeType}' == '_PelukisBola',
      ),
    );
    final pelukis = penguji.widget<CustomPaint>(lukisan).painter as dynamic;
    final permainan = pelukis.permainan as PermainanBola;
    return penguji.getTopLeft(lukisan) + permainan.letak;
  }

  /// Geseran mendatar sejauh [jarak] ke arah tengah, supaya jarinya tetap di dalam arena.
  Offset keTengah(WidgetTester penguji, double jarak) {
    final tengah = penguji.getCenter(find.byType(KejarBola)).dx;
    return Offset(letakBola(penguji).dx < tengah ? jarak : -jarak, 0);
  }

  Future<void> jawab(WidgetTester penguji, {required bool benar}) async {
    final soal = find.byType(HitungCepat);
    final [kiri, kanan] = [
      for (final satu in penguji.widgetList<AngkaCair>(
        find.descendant(of: soal, matching: find.byType(AngkaCair)),
      ))
        int.parse(satu.teks),
    ];
    bool ada(String operasi) => find.text(operasi).evaluate().isNotEmpty;
    final hasil = ada('+')
        ? kiri + kanan
        : ada('−')
        ? kiri - kanan
        : kiri * kanan;
    for (final satu in '${benar ? hasil : hasil + 1}'.split('')) {
      await penguji.tap(find.text(satu));
      await penguji.pump();
    }
    await penguji.tap(find.bySemanticsLabel(Teks.kirimJawaban));
    await penguji.pump();
  }

  testWidgets('bola yang diketuk dilaporkan benar', (penguji) async {
    await buka(penguji, 'BOLA', 2);
    expect(find.text(Teks.kejarBola), findsOne);
    expect(angka('2'), findsOne);
    await penguji.tapAt(letakBola(penguji));
    await penguji.pump();
    expect(laporan(), ['BENAR']);
  });

  testWidgets('bola yang ditebas dilaporkan sekali saja', (penguji) async {
    await buka(penguji, 'BOLA', 2);
    final pusat = letakBola(penguji);
    final samping = keTengah(penguji, 90);
    final jari = await penguji.startGesture(pusat + samping);
    await jari.moveTo(pusat - samping);
    await jari.moveTo(pusat + samping);
    await jari.up();
    expect(laporan(), ['BENAR']);
  });

  testWidgets('menggosok layar terus-menerus tidak dihitung', (penguji) async {
    await buka(penguji, 'BOLA', 2);
    final pusat = letakBola(penguji);
    final jari = await penguji.startGesture(pusat + keTengah(penguji, 120));
    await jari.moveTo(pusat, timeStamp: const Duration(milliseconds: 400));
    await jari.up();
    expect(laporan(), isEmpty);
  });

  testWidgets('tiga kali meleset dianggap gagal', (penguji) async {
    await buka(penguji, 'BOLA', 4);
    for (var i = 0; i < 3; i++) {
      expect(laporan(), isEmpty);
      await penguji.tapAt(letakBola(penguji) + keTengah(penguji, 75));
      await penguji.pump();
    }
    expect(laporan(), ['GAGAL']);
  });

  testWidgets('bola yang dibiarkan membuat hitungan diulang', (penguji) async {
    await buka(penguji, 'BOLA', 3);
    await penguji.pump(const Duration(seconds: 5));
    expect(laporan(), ['GAGAL']);

    tiruan.siarkanDering('BOLA', target: 10);
    await tungguDering(penguji);
    expect(find.text(Teks.ulangDariNol), findsOne);
  });

  testWidgets('selama belum ada yang kena tidak ada yang dilaporkan', (
    penguji,
  ) async {
    await buka(penguji, 'BOLA', 0);
    await penguji.pump(const Duration(seconds: 9));
    expect(laporan(), isEmpty);
  });

  testWidgets('jawaban benar dan salah dilaporkan apa adanya', (penguji) async {
    await buka(penguji, 'HITUNG', 1);
    expect(find.text(Teks.jawabSoal), findsOne);
    await jawab(penguji, benar: true);
    expect(laporan(), ['BENAR']);
    await jawab(penguji, benar: false);
    expect(laporan(), ['BENAR', 'GAGAL']);
    expect(find.text(Teks.salah), findsOne);
  });

  testWidgets('jalan darurat tetap tersedia di tantangan layar', (
    penguji,
  ) async {
    await buka(penguji, 'HITUNG', 0);
    final jari = await penguji.startGesture(
      penguji.getCenter(find.byType(TombolTahan)),
    );
    await penguji.pump();
    await penguji.pump(const Duration(seconds: 61));
    expect(tiruan.dipanggil('pakaiJalanDarurat'), isTrue);
    await jari.up();
  });
}
