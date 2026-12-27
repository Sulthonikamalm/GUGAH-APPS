import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/jembatan/model.dart';

import 'bantuan/jembatan_tiruan.dart';

void main() {
  test('alarm bolak-balik JSON tanpa kehilangan isi', () {
    for (final json in contohData['alarm'] as List) {
      expect(Alarm.dariJson(json as Json).keJson(), json);
    }
  });

  test('nada, jadwal, dan hasil periksa terbaca sesuai kontrak', () {
    final nada = Nada.dariJson((contohData['nada'] as List).last as Json);
    expect(
      (nada.nama, nada.durasiMs, nada.bawaan),
      ('Lagu saya', 185000, false),
    );

    final jadwal = JadwalBerikutnya.dariJson(
      contohData['jadwalBerikutnya'] as Json,
    );
    expect(jadwal.idAlarm, 'a1');
    expect(jadwal.waktuBunyi.toUtc(), DateTime.utc(2026, 12, 28, 22));

    final periksa = [
      for (final json in contohData['hasilPeriksa'] as List)
        HasilPeriksa.dariJson(json as Json),
    ];
    expect(periksa.map((satu) => (satu.jenis, satu.terpenuhi)), [
      (JenisSyarat.alarmTepat, true),
      (JenisSyarat.baterai, false),
    ]);
  });

  test('keadaan dering terbaca lengkap dengan catatannya', () {
    final keadaan = KeadaanDering.dariJson(contohData['keadaanDering'] as Json);
    expect(
      (keadaan.tahap, keadaan.hitungan, keadaan.target),
      (Tahap.langkah, 12, 30),
    );
    expect(keadaan.sisaDetik, isNull);
    expect(keadaan.catatan, 'Presentasi jam 7. Baju sudah disetrika.');
  });

  test('hentakan terbaca, dan lagu panjang diputar sampai detik ke-120', () {
    final hentakan = Hentakan.dariJson(
      (contohData['hentakan'] as List).last as Json,
    );
    expect(
      (hentakan.mulaiMs, hentakan.durasiMs, hentakan.kekuatan),
      (2000, 160, 180),
    );
    final putaran = [
      for (final json in contohData['nada'] as List)
        Nada.dariJson(json as Json).putaranMs,
    ];
    expect(putaran, [8000, 120000]);
  });

  test('kode kesalahan asing tidak membuat aplikasi gagal', () {
    expect(KodeKesalahan.dari('SESI_AKTIF'), KodeKesalahan.sesiAktif);
    expect(KodeKesalahan.dari('ENTAH'), KodeKesalahan.tidakDikenal);
  });
}
