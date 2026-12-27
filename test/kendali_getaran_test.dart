import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/fitur/getaran/kendali_getaran.dart';
import 'package:gugah/jembatan/jembatan.dart';
import 'package:gugah/jembatan/model.dart';

import 'bantuan/jembatan_tiruan.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late JembatanTiruan tiruan;
  late KendaliGetaran kendali;

  setUp(() {
    tiruan = JembatanTiruan();
    kendali = KendaliGetaran(
      Jembatan(),
      Nada.dariJson((contohData['nada'] as List).first as Json),
      const PengaturanGetar(),
    );
  });

  test('mulai dari memuat lalu siap dengan ringkasan getaran', () async {
    expect(kendali.keadaan, isA<GetaranMemuat>());
    await kendali.susun();
    final siap = kendali.keadaan as GetaranSiap;
    expect(siap.terpanjangMs, 1840);
    expect(siap.porsiGetar(8000), 0.25);
  });

  test('nada yang hilang menjadi keadaan gagal', () async {
    tiruan.jawaban['susunPola'] = KodeKesalahan.nadaTidakAda;
    await kendali.susun();
    expect((kendali.keadaan as GetaranGagal).kode, KodeKesalahan.nadaTidakAda);
  });

  test('perubahan langsung terasa selama nada dicoba', () async {
    await kendali.cobaAtauBerhenti();
    await kendali.ubah(const PengaturanGetar(kerapatan: 5));
    final dicoba = tiruan.isiTerakhir('mulaiPratinjau');
    expect(dicoba['idNada'], 'gugah');
    expect((dicoba['pengaturan'] as Json)['kerapatan'], 5);

    await kendali.cobaAtauBerhenti();
    expect(tiruan.panggilanMasuk.last.method, 'hentikanPratinjau');
  });

  test(
    'pratinjau yang ditolak mengembalikan tombol ke keadaan henti',
    () async {
      tiruan.jawaban['mulaiPratinjau'] = KodeKesalahan.sesiAktif;
      await kendali.cobaAtauBerhenti();
      expect(kendali.berbunyi, isFalse);
      expect((kendali.keadaan as GetaranGagal).kode, KodeKesalahan.sesiAktif);
    },
  );

  test('menutup layar menghentikan pratinjau', () async {
    await kendali.cobaAtauBerhenti();
    kendali.dispose();
    expect(tiruan.panggilanMasuk.last.method, 'hentikanPratinjau');
  });
}
