import 'package:flutter/material.dart';

import '../jembatan/model.dart';

/// Seluruh teks antarmuka Flutter. Teks notifikasi ada di `strings.xml`.
abstract final class Teks {
  static const namaAplikasi = 'Gugah';

  static const tanpaAlarm = 'Malam ini belum ada yang membangunkan Anda.';
  static const alarmLain = 'Alarm lain';
  static const cobaLagi = 'Coba lagi';
  static const nyalakanAlarm = 'Nyalakan alarm';

  static const peringatanKesiapan = 'Supaya alarm bisa diandalkan';

  static const alarmBaru = 'Alarm baru';
  static const ubahAlarm = 'Ubah alarm';
  static const kembali = 'Kembali';
  static const simpanAlarm = 'Simpan';
  static const hapusAlarm = 'Hapus alarm';
  static const nada = 'Nada';
  static const contohLabel = 'Beri nama, misalnya kuliah pagi';
  static const contohCatatan =
      'Tulis pesan untuk diri Anda besok pagi. Muncul besar saat alarm berbunyi.';
  static const tantangan = 'Tantangan';
  static const penjelasanTantangan =
      'Alarm baru berhenti setelah keduanya selesai. Lima menit kemudian Anda ditanya lagi.';
  static const goyangkan = 'Goyangkan HP';
  static const berjalan = 'Berjalan';
  static String kali(int jumlah) => '$jumlah kali';
  static String langkah(int jumlah) => '$jumlah langkah';
  static String ringkasanTantangan(Alarm alarm) =>
      '${alarm.targetGoyangan} goyangan, lalu ${alarm.targetLangkah} langkah';
  static const jam = 'Jam';
  static const menit = 'Menit';

  static const getaran = 'Getaran';
  static const pakaiGetaran = 'Pakai getaran ini';
  static const coba = 'Coba';
  static const berhenti = 'Berhenti';
  static const contohHariIni = 'Contohnya memakai nada hari ini.';
  static const petunjukTambah = 'Ketuk garis waktu untuk menambah getaran.';
  static const tambahanPenuh = 'Sudah 20 getaran tambahan, batas terbanyak.';
  static const kerapatan = 'Kerapatan';
  static const kekuatan = 'Kekuatan';
  static const mulaiPada = 'Mulai';
  static const lamaGetar = 'Lama';
  static const ulang = 'Ulangi';
  static const selesai = 'Selesai';
  static const sekali = 'Sekali saja';

  static const _kerapatan = [
    'Jarang',
    'Santai',
    'Sedang',
    'Rapat',
    'Tanpa ampun',
  ];
  static const _kekuatan = ['Ringan', 'Kuat', 'Hebat'];

  static String namaKerapatan(int tingkat) => _kerapatan[tingkat - 1];
  static String namaKekuatan(int tingkat) => _kekuatan[tingkat - 1];

  static String detik(int ms) =>
      '${(ms / 1000).toStringAsFixed(ms % 100 == 0 ? 1 : 2).replaceAll('.', ',')} detik';

  static String persen(num bagian) => '${(bagian * 100).round()}%';

  static String ulangTiap(int? ms) => ms == null ? sekali : 'Tiap ${detik(ms)}';

  static String rasaGetaran(num bagian, int terpanjangMs) =>
      'Bergetar ${persen(bagian)} dari waktu, paling lama ${detik(terpanjangMs)}.';

  static const pilihNada = 'Pilih nada';
  static const ambilDariHp = 'Pakai lagu dari HP';
  static const batasLagu = 'Paling besar 20 MB';
  static const pakaiNada = 'Pakai nada ini';

  static const buangPerubahan = 'Perubahan belum disimpan. Buang?';
  static const buang = 'Buang perubahan';
  static const lanjutMengubah = 'Lanjut mengubah';
  static const yakinHapus = 'Hapus alarm ini?';
  static const hapus = 'Hapus';
  static const batal = 'Batal';

  static const goyangkanHp = 'Goyangkan HP';
  static const jalanSekarang = 'Jalan sekarang';
  static const tetapBangun = 'Bagus, tetap bangun';
  static const masihBangun = 'Masih bangun?';
  static const sudahBangun = 'Tahan 3 detik, saya bangun';
  static const jalanDarurat = 'Darurat: tahan 60 detik';
  static const menujuCekUlang = 'menuju cek ulang';
  static const sebelumBerbunyi = 'detik sebelum alarm berbunyi lagi';
  static String dariGoyangan(int target) => 'dari $target goyangan';
  static String dariLangkah(int target) => 'dari $target langkah';
  static const janganLepas = 'Jangan dilepas';
  static const detikLagi = 'detik lagi';

  static const _hariSingkat = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _hariLengkap = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static String namaHari(int hari) => _hariSingkat[hari - 1];

  /// Hari berurutan diringkas, misalnya "Sen–Rab, Jum". [hari] harus urut.
  static String ringkasanHari(List<int> hari) {
    if (hari.isEmpty) return 'Sekali saja';
    if (hari.length == _hariSingkat.length) return 'Setiap hari';
    final kelompok = <List<int>>[];
    for (final satu in hari) {
      if (kelompok.isNotEmpty && kelompok.last.last == satu - 1) {
        kelompok.last.add(satu);
      } else {
        kelompok.add([satu]);
      }
    }
    return kelompok
        .map(
          (satu) => satu.length > 2
              ? '${namaHari(satu.first)}–${namaHari(satu.last)}'
              : satu.map(namaHari).join(', '),
        )
        .join(', ');
  }

  /// Label bila ada, lalu hari berulangnya.
  static List<String> rincian(Alarm alarm) => [
    if (alarm.label.isNotEmpty) alarm.label,
    ringkasanHari(alarm.hari),
  ];

  static String kapan(DateTime waktu, DateTime sekarang) {
    final selisih = DateUtils.dateOnly(
      waktu,
    ).difference(DateUtils.dateOnly(sekarang)).inDays;
    return switch (selisih) {
      0 => 'Hari ini',
      1 => 'Besok',
      _ => _hariLengkap[waktu.weekday - 1],
    };
  }

  static String sisaWaktu(Duration sisa) {
    // Dibulatkan ke atas supaya tidak pernah tertulis 0 menit lagi.
    final menit = (sisa.inSeconds / Duration.secondsPerMinute).ceil();
    final hari = menit ~/ Duration.minutesPerDay;
    final jam = menit % Duration.minutesPerDay ~/ Duration.minutesPerHour;
    final sisaMenit = menit % Duration.minutesPerHour;
    return [
      if (hari > 0) '$hari hari',
      if (jam > 0) '$jam jam',
      if (hari == 0 && sisaMenit > 0) '$sisaMenit menit',
      'lagi',
    ].join(' ');
  }

  static String sifatNada(Nada nada) => switch (nada.id) {
    'gugah' => 'Tajam dan mendesak',
    'sirene' => 'Naik turun, sulit diabaikan',
    'genderang' => 'Tabuhan yang makin keras',
    'klakson' => 'Kasar dan mengagetkan',
    'arkade' => 'Cepat, seperti gim lama',
    'lonceng' => 'Jernih dan berdenting',
    'gamelan' => 'Logam Jawa dengan gong',
    'fajar' => 'Lembut, lalu makin ramai',
    idNadaBergilir => 'Tidak terulang sampai semua nada kebagian',
    _ => 'Lagu, ${_panjang(nada.durasiMs)}',
  };

  static String _panjang(int durasiMs) {
    final detik = durasiMs ~/ Duration.millisecondsPerSecond;
    return waktu(detik ~/ 60, detik % 60);
  }

  static String waktu(int jam, int menit) =>
      '${'$jam'.padLeft(2, '0')}.${'$menit'.padLeft(2, '0')}';

  static String namaSyarat(JenisSyarat jenis) => switch (jenis) {
    JenisSyarat.alarmTepat => 'Izinkan alarm tepat waktu',
    JenisSyarat.notifikasi => 'Izinkan notifikasi',
    JenisSyarat.layarPenuh => 'Izinkan tampil di layar kunci',
    JenisSyarat.sensorLangkah => 'Izinkan penghitung langkah',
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
    KodeKesalahan.nadaTidakAda => 'Lagu ini sudah tidak ada. Pilih nada lain.',
    KodeKesalahan.formatTidakDidukung =>
      'Berkas ini tidak bisa diputar. Coba lagu lain.',
    KodeKesalahan.ruangPenuh =>
      'Lagu lebih dari 20 MB atau ruang HP penuh. Coba lagu yang lebih kecil.',
    KodeKesalahan.tahapTidakSesuai => 'Alarm sudah tidak berdering.',
    KodeKesalahan.tidakDikenal =>
      'Terjadi kesalahan. Tutup lalu buka lagi Gugah.',
  };
}
