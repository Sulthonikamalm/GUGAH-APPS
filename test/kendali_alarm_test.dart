import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/fitur/alarm/kendali_alarm.dart';
import 'package:gugah/jembatan/jembatan.dart';
import 'package:gugah/jembatan/model.dart';

import 'bantuan/jembatan_tiruan.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late JembatanTiruan tiruan;
  late KendaliAlarm kendali;

  setUp(() {
    tiruan = JembatanTiruan();
    kendali = KendaliAlarm(Jembatan());
    addTearDown(kendali.dispose);
  });

  test('mulai dari memuat lalu siap', () async {
    tiruan.jawaban['periksaKesiapan'] = jsonEncode(contohData['hasilPeriksa']);
    expect(kendali.keadaan, isA<AlarmMemuat>());

    await kendali.muat();

    final siap = kendali.keadaan as AlarmSiap;
    expect(siap.daftarAlarm.map((alarm) => alarm.id), ['a1', 'a2']);
    expect(siap.syaratKurang.single.jenis, JenisSyarat.baterai);
    expect(siap.nadaUntuk('sudah-hilang').id, idNadaCadangan);
  });

  test('data rusak menjadi keadaan gagal, dan bisa dimuat ulang', () async {
    tiruan.jawaban['ambilSemuaAlarm'] = KodeKesalahan.dataRusak;
    await kendali.muat();
    expect((kendali.keadaan as AlarmGagal).kode, KodeKesalahan.dataRusak);

    tiruan.jawaban['ambilSemuaAlarm'] = '[]';
    await kendali.muat();
    expect((kendali.keadaan as AlarmSiap).daftarAlarm, isEmpty);
  });

  test('penolakan simpan dikembalikan sebagai kode', () async {
    tiruan.jawaban['simpanAlarm'] = KodeKesalahan.syaratBelumTerpenuhi;
    expect(
      await kendali.simpan(const Alarm(jam: 5, menit: 0)),
      KodeKesalahan.syaratBelumTerpenuhi,
    );
  });

  test('batal memilih lagu bukan kesalahan', () async {
    expect(await kendali.pilihNada(), (null, null));
    tiruan.jawaban['pilihNada'] = KodeKesalahan.ruangPenuh;
    expect(await kendali.pilihNada(), (null, KodeKesalahan.ruangPenuh));
  });
}
