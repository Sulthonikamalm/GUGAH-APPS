import '../jembatan/model.dart';

/// Seluruh teks antarmuka Flutter. Teks notifikasi ada di `strings.xml`.
abstract final class Teks {
  static const namaAplikasi = 'Gugah';

  static const alarmSaya = 'Alarm saya';
  static const tambahAlarm = 'Tambah alarm';
  static const belumAdaAlarm = 'Belum ada alarm';
  static const ajakanTambah =
      'Tambahkan alarm pertama supaya Gugah bisa membangunkan Anda.';
  static const cobaLagi = 'Coba lagi';

  static const peringatanKesiapan = 'Alarm belum bisa diandalkan';
  static const ketukUntukMembuka = 'Ketuk untuk membuka pengaturan';

  static const alarmBaru = 'Alarm baru';
  static const ubahAlarm = 'Ubah alarm';
  static const simpanAlarm = 'Simpan alarm';
  static const hapusAlarm = 'Hapus alarm';
  static const ulangiPada = 'Ulangi pada';
  static const sekaliPakai = 'Sekali saja';
  static const label = 'Label';
  static const contohLabel = 'Misalnya: kuliah pagi';
  static const nada = 'Nada dan getaran';
  static const jam = 'Jam';
  static const menit = 'Menit';

  static const pilihNada = 'Pilih nada';
  static const nadaBawaan = 'Nada bawaan';
  static const nadaPilihan = 'Lagu dari HP Anda';
  static const ambilDariHp = 'Ambil lagu dari HP';
  static const pakaiNada = 'Pakai nada ini';

  static const buangPerubahan = 'Buang perubahan?';
  static const perubahanHilang = 'Perubahan alarm ini belum disimpan.';
  static const buang = 'Buang';
  static const lanjutMengubah = 'Lanjut mengubah';
  static const yakinHapus = 'Hapus alarm ini?';
  static const hapus = 'Hapus';
  static const batal = 'Batal';

  static const waktunyaBangun = 'Waktunya bangun';
  static const jalanDarurat = 'Tahan untuk menghentikan alarm';
  static const janganLepas = 'Jangan dilepas';
  static String sisaDetik(int detik) => '$detik detik lagi';

  static const _namaHari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  static String namaHari(int hari) => _namaHari[hari - 1];

  static String ringkasanHari(List<int> hari) {
    final urut = [...hari]..sort();
    return switch (urut) {
      [] => sekaliPakai,
      [1, 2, 3, 4, 5, 6, 7] => 'Setiap hari',
      [1, 2, 3, 4, 5] => 'Hari kerja',
      [6, 7] => 'Akhir pekan',
      _ => urut.map(namaHari).join(', '),
    };
  }

  static String waktu(int jam, int menit) =>
      '${'$jam'.padLeft(2, '0')}.${'$menit'.padLeft(2, '0')}';

  static String namaSyarat(JenisSyarat jenis) => switch (jenis) {
    JenisSyarat.alarmTepat => 'Izinkan alarm tepat waktu',
    JenisSyarat.notifikasi => 'Izinkan notifikasi',
    JenisSyarat.layarPenuh => 'Izinkan tampil di layar kunci',
    JenisSyarat.baterai => 'Matikan pembatasan baterai',
    JenisSyarat.janganGanggu => 'Matikan mode senyap total',
  };

  static String kesalahan(KodeKesalahan kode) => switch (kode) {
    KodeKesalahan.dataRusak =>
      'Data tersimpan rusak dan tidak bisa dibaca. Salinannya disimpan, dan Gugah mulai dari kosong. Periksa lagi alarm Anda.',
    KodeKesalahan.sesiAktif =>
      'Alarm sedang berdering, jadi belum bisa diubah.',
    KodeKesalahan.syaratBelumTerpenuhi =>
      'Izinkan dulu syarat di bagian atas, baru alarm bisa diaktifkan.',
    KodeKesalahan.formatTidakDidukung =>
      'Berkas ini tidak bisa diputar. Coba lagu lain.',
    KodeKesalahan.ruangPenuh =>
      'Lagu lebih dari 20 MB atau ruang HP penuh. Coba lagu yang lebih kecil.',
    KodeKesalahan.tahapTidakSesuai => 'Alarm sudah tidak berdering.',
    KodeKesalahan.tidakDikenal =>
      'Terjadi kesalahan. Tutup lalu buka lagi Gugah.',
  };
}
