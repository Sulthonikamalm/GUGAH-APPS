import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/jembatan/model.dart';

import 'bantuan/jembatan_tiruan.dart';

void main() {
  test('alarm bolak-balik JSON tanpa kehilangan isi', () {
    for (final json in contohData['alarm'] as List) {
      expect(Alarm.dariJson(json as Json).keJson(), json);
    }
  });

  test(
    'nada, jadwal, keadaan dering, dan hasil periksa terbaca sesuai kontrak',
    () {
      final nada = Nada.dariJson((contohData['nada'] as List).last as Json);
      expect(
        (nada.nama, nada.durasiMs, nada.bawaan),
        ('Lagu saya', 185000, false),
      );

      final keadaan = KeadaanDering.dariJson(
        contohData['keadaanDering'] as Json,
      );
      expect((keadaan.tahap, keadaan.sisaDetik), (Tahap.goyang, null));

      final jadwal = JadwalBerikutnya.dariJson(
        contohData['jadwalBerikutnya'] as Json,
      );
      expect(jadwal.idAlarm, 'a1');
      expect(jadwal.waktuBunyi.toUtc(), DateTime.utc(2026, 12, 28, 22));

      final periksa = [
        for (final json in contohData['hasilPeriksa'] as List)
          HasilPeriksa.dariJson(json as Json),
      ];
      expect(periksa.map((satu) => (satu.jenis, satu.terpenuhi, satu.wajib)), [
        (JenisSyarat.alarmTepat, true, true),
        (JenisSyarat.baterai, false, false),
      ]);
    },
  );

  test('kode kesalahan asing tidak membuat aplikasi gagal', () {
    expect(KodeKesalahan.dari('SESI_AKTIF'), KodeKesalahan.sesiAktif);
    expect(KodeKesalahan.dari('ENTAH'), KodeKesalahan.tidakDikenal);
  });
}
