import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/bersama/teks.dart';

void main() {
  test('hari berurutan diringkas menjadi rentang', () {
    expect(Teks.ringkasanHari([]), 'Sekali saja');
    expect(Teks.ringkasanHari([1, 2, 3, 4, 5, 6, 7]), 'Setiap hari');
    expect(Teks.ringkasanHari([1, 2, 3, 4, 5]), 'Sen–Jum');
    expect(Teks.ringkasanHari([1, 2, 3, 5]), 'Sen–Rab, Jum');
    expect(Teks.ringkasanHari([6, 7]), 'Sab, Min');
  });

  test('sisa waktu dibulatkan ke atas dan tidak pernah nol', () {
    expect(Teks.sisaWaktu(const Duration(seconds: 20)), '1 menit lagi');
    expect(Teks.sisaWaktu(const Duration(hours: 1)), '1 jam lagi');
    expect(
      Teks.sisaWaktu(const Duration(hours: 7, minutes: 12)),
      '7 jam 12 menit lagi',
    );
    expect(
      Teks.sisaWaktu(const Duration(days: 2, hours: 3, minutes: 5)),
      '2 hari 3 jam lagi',
    );
  });

  test('hari bunyi disebut relatif terhadap hari ini', () {
    final malam = DateTime(2026, 12, 27, 23, 30);
    expect(Teks.kapan(DateTime(2026, 12, 27, 23, 45), malam), 'Hari ini');
    expect(Teks.kapan(DateTime(2026, 12, 28, 5), malam), 'Besok');
    expect(Teks.kapan(DateTime(2026, 12, 30, 5), malam), 'Rabu');
  });
}
