/// Model kontrak jembatan. Bentuk JSON-nya sama dengan `PemetaJson` di Kotlin.
library;

import 'dart:math';

import 'package:flutter/foundation.dart';

typedef Json = Map<String, dynamic>;

const targetGoyanganBawaan = 20;
const targetLangkahBawaan = 30;

/// Nada berganti setiap hari supaya otak tidak terbiasa.
const idNadaBergilir = 'bergilir';

/// Selalu ada, dan dibunyikan Kotlin saat nada pilihan hilang.
const idNadaCadangan = 'gugah';

@immutable
class Alarm {
  const Alarm({
    required this.jam,
    required this.menit,
    this.id = '',
    this.hari = const [],
    this.label = '',
    this.catatan = '',
    this.aktif = true,
    this.idNada = idNadaBergilir,
    this.pengaturanGetar = const PengaturanGetar(),
    this.targetGoyangan = targetGoyanganBawaan,
    this.targetLangkah = targetLangkahBawaan,
    this.disimpanPada = 0,
  });

  Alarm.dariJson(Json json)
    : id = json['id'] as String,
      jam = json['jam'] as int,
      menit = json['menit'] as int,
      hari = List<int>.from(json['hari'] as List),
      label = json['label'] as String,
      catatan = json['catatan'] as String,
      aktif = json['aktif'] as bool,
      idNada = json['idNada'] as String,
      pengaturanGetar = PengaturanGetar.dariJson(
        json['pengaturanGetar'] as Json,
      ),
      targetGoyangan = json['targetGoyangan'] as int,
      targetLangkah = json['targetLangkah'] as int,
      disimpanPada = json['disimpanPada'] as int;

  /// Kosong berarti alarm belum pernah disimpan.
  final String id;
  final int jam;
  final int menit;

  /// Angka 1 (Senin) sampai 7 (Minggu). Kosong berarti sekali pakai.
  final List<int> hari;
  final String label;

  /// Pesan untuk diri sendiri yang muncul saat alarm berbunyi.
  final String catatan;
  final bool aktif;
  final String idNada;
  final PengaturanGetar pengaturanGetar;
  final int targetGoyangan;
  final int targetLangkah;
  final int disimpanPada;

  Alarm salin({
    int? jam,
    int? menit,
    List<int>? hari,
    String? label,
    String? catatan,
    bool? aktif,
    String? idNada,
    PengaturanGetar? pengaturanGetar,
    int? targetGoyangan,
    int? targetLangkah,
  }) => Alarm(
    id: id,
    jam: jam ?? this.jam,
    menit: menit ?? this.menit,
    hari: hari ?? this.hari,
    label: label ?? this.label,
    catatan: catatan ?? this.catatan,
    aktif: aktif ?? this.aktif,
    idNada: idNada ?? this.idNada,
    pengaturanGetar: pengaturanGetar ?? this.pengaturanGetar,
    targetGoyangan: targetGoyangan ?? this.targetGoyangan,
    targetLangkah: targetLangkah ?? this.targetLangkah,
    disimpanPada: disimpanPada,
  );

  Json keJson() => {
    'id': id,
    'jam': jam,
    'menit': menit,
    'hari': hari,
    'label': label,
    'catatan': catatan,
    'aktif': aktif,
    'idNada': idNada,
    'pengaturanGetar': pengaturanGetar.keJson(),
    'targetGoyangan': targetGoyangan,
    'targetLangkah': targetLangkah,
    'disimpanPada': disimpanPada,
  };
}

@immutable
class JadwalBerikutnya {
  JadwalBerikutnya.dariJson(Json json)
    : idAlarm = json['idAlarm'] as String,
      waktuBunyi = DateTime.fromMillisecondsSinceEpoch(
        json['waktuBunyi'] as int,
      );

  final String idAlarm;
  final DateTime waktuBunyi;
}

@immutable
class PengaturanGetar {
  const PengaturanGetar({
    this.kerapatan = 4,
    this.kekuatan = 3,
    this.tambahan = const [],
  });

  PengaturanGetar.dariJson(Json json)
    : kerapatan = json['kerapatan'] as int,
      kekuatan = json['kekuatan'] as int,
      tambahan = [
        for (final satu in json['tambahan'] as List)
          TambahanGetar.dariJson(satu as Json),
      ];

  static const tambahanMaksimum = 20;

  /// 1 (jarang) sampai 5 (tanpa ampun).
  final int kerapatan;

  /// 1 (ringan) sampai 3 (hebat).
  final int kekuatan;
  final List<TambahanGetar> tambahan;

  PengaturanGetar salin({
    int? kerapatan,
    int? kekuatan,
    List<TambahanGetar>? tambahan,
  }) => PengaturanGetar(
    kerapatan: kerapatan ?? this.kerapatan,
    kekuatan: kekuatan ?? this.kekuatan,
    tambahan: tambahan ?? this.tambahan,
  );

  Json keJson() => {
    'kerapatan': kerapatan,
    'kekuatan': kekuatan,
    'tambahan': [for (final satu in tambahan) satu.keJson()],
  };
}

@immutable
class TambahanGetar {
  const TambahanGetar({
    required this.mulaiMs,
    this.durasiMs = 400,
    this.kekuatan = 255,
    this.ulangTiapMs,
  });

  TambahanGetar.dariJson(Json json)
    : mulaiMs = json['mulaiMs'] as int,
      durasiMs = json['durasiMs'] as int,
      kekuatan = json['kekuatan'] as int,
      ulangTiapMs = json['ulangTiapMs'] as int?;

  final int mulaiMs;
  final int durasiMs;
  final int kekuatan;

  /// Kosong berarti sekali saja.
  final int? ulangTiapMs;

  Json keJson() => {
    'mulaiMs': mulaiMs,
    'durasiMs': durasiMs,
    'kekuatan': kekuatan,
    'ulangTiapMs': ulangTiapMs,
  };
}

@immutable
class Hentakan {
  Hentakan.dariJson(Json json)
    : mulaiMs = json['mulaiMs'] as int,
      durasiMs = json['durasiMs'] as int,
      kekuatan = json['kekuatan'] as int;

  final int mulaiMs;
  final int durasiMs;
  final int kekuatan;
}

@immutable
class Nada {
  Nada.dariJson(Json json)
    : id = json['id'] as String,
      nama = json['nama'] as String,
      durasiMs = json['durasiMs'] as int,
      bawaan = json['bawaan'] as bool;

  final String id;
  final String nama;
  final int durasiMs;
  final bool bawaan;

  /// Lagu panjang diulang di detik ke-120, sama dengan batas analisis di Kotlin.
  int get putaranMs => min(durasiMs, 120000);
}

enum Tahap {
  goyang('GOYANG'),
  langkah('LANGKAH'),
  jedaCek('JEDA_CEK'),
  cekUlang('CEK_ULANG');

  const Tahap(this.kode);
  final String kode;
}

@immutable
class KeadaanDering {
  KeadaanDering.dariJson(Json json)
    : tahap = Tahap.values.firstWhere((satu) => satu.kode == json['tahap']),
      hitungan = json['hitungan'] as int,
      target = json['target'] as int,
      sisaDetik = json['sisaDetik'] as int?,
      catatan = json['catatan'] as String;

  final Tahap tahap;
  final int hitungan;
  final int target;

  /// Hanya ada di tahap yang punya hitungan mundur.
  final int? sisaDetik;
  final String catatan;
}

enum JenisSyarat {
  alarmTepat('ALARM_TEPAT'),
  notifikasi('NOTIFIKASI'),
  layarPenuh('LAYAR_PENUH'),
  sensorLangkah('SENSOR_LANGKAH'),
  baterai('BATERAI'),
  janganGanggu('JANGAN_GANGGU');

  const JenisSyarat(this.kode);
  final String kode;
}

@immutable
class HasilPeriksa {
  HasilPeriksa.dariJson(Json json)
    : jenis = JenisSyarat.values.firstWhere(
        (satu) => satu.kode == json['jenis'],
      ),
      terpenuhi = json['status'] == 'TERPENUHI';

  final JenisSyarat jenis;
  final bool terpenuhi;
}

enum KodeKesalahan {
  dataRusak('DATA_RUSAK'),
  sesiAktif('SESI_AKTIF'),
  syaratBelumTerpenuhi('SYARAT_BELUM_TERPENUHI'),
  nadaTidakAda('NADA_TIDAK_ADA'),
  formatTidakDidukung('FORMAT_TIDAK_DIDUKUNG'),
  ruangPenuh('RUANG_PENUH'),
  tahapTidakSesuai('TAHAP_TIDAK_SESUAI'),
  tidakDikenal('TIDAK_DIKENAL');

  const KodeKesalahan(this.kode);
  final String kode;

  static KodeKesalahan dari(String kode) => values.firstWhere(
    (satu) => satu.kode == kode,
    orElse: () => tidakDikenal,
  );
}
