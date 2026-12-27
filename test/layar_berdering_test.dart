import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/aplikasi.dart';
import 'package:gugah/bersama/komponen/tombol_tahan.dart';
import 'package:gugah/bersama/teks.dart';
import 'package:gugah/jembatan/jembatan.dart';
import 'package:gugah/jembatan/model.dart';

import 'bantuan/jembatan_tiruan.dart';

void main() {
  late JembatanTiruan tiruan;

  Future<void> bukaSaatBerdering(WidgetTester penguji) async {
    tiruan = JembatanTiruan();
    await penguji.pumpWidget(AplikasiGugah(jembatan: Jembatan()));
    await penguji.pumpAndSettle();
    tiruan.siarkanDering(berdering: true);
    await penguji.pumpAndSettle();
  }

  testWidgets('muncul saat dering dan hilang saat sesi selesai', (
    penguji,
  ) async {
    await bukaSaatBerdering(penguji);
    expect(find.text(Teks.waktunyaBangun), findsOneWidget);

    tiruan.siarkanDering(berdering: false);
    await penguji.pumpAndSettle();
    expect(find.text(Teks.waktunyaBangun), findsNothing);
    expect(find.text(Teks.tambahAlarm), findsOneWidget);
  });

  testWidgets('tombol kembali tidak menutup layar', (penguji) async {
    await bukaSaatBerdering(penguji);
    await penguji.binding.handlePopRoute();
    await penguji.pumpAndSettle();
    expect(find.text(Teks.waktunyaBangun), findsOneWidget);
  });

  testWidgets('jalan darurat butuh 60 detik tanpa lepas', (penguji) async {
    await bukaSaatBerdering(penguji);
    final titik = penguji.getCenter(find.byType(TombolTahan));

    final pertama = await penguji.startGesture(titik);
    await penguji.pump();
    await penguji.pump(const Duration(seconds: 59));
    await pertama.up();
    await penguji.pump(const Duration(seconds: 5));
    expect(tiruan.dipanggil('pakaiJalanDarurat'), isFalse);

    final kedua = await penguji.startGesture(titik);
    await penguji.pump();
    await penguji.pump(const Duration(seconds: 59));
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
    await bukaSaatBerdering(penguji);
    final jari = await penguji.startGesture(
      penguji.getCenter(find.byType(TombolTahan)),
    );
    await penguji.pump();
    await penguji.pump(const Duration(seconds: 30));
    expect(tiruan.dipanggil('pakaiJalanDarurat'), isFalse);
    await jari.up();
  });

  testWidgets('penolakan jalan darurat ditampilkan', (penguji) async {
    await bukaSaatBerdering(penguji);
    tiruan.jawaban['pakaiJalanDarurat'] = KodeKesalahan.tahapTidakSesuai;
    final jari = await penguji.startGesture(
      penguji.getCenter(find.byType(TombolTahan)),
    );
    await penguji.pump();
    await penguji.pump(const Duration(seconds: 61));
    await penguji.pump();
    expect(
      find.text(Teks.kesalahan(KodeKesalahan.tahapTidakSesuai)),
      findsOneWidget,
    );
    await jari.up();
  });
}
