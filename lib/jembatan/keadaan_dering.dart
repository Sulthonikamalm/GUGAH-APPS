import 'package:flutter/foundation.dart';

typedef Json = Map<String, dynamic>;

/// Urutannya sama dengan urutan pengerjaannya saat alarm berbunyi.
enum Tahap {
  goyang('GOYANG'),
  hitung('HITUNG'),
  bola('BOLA'),
  langkah('LANGKAH'),
  jedaCek('JEDA_CEK'),
  cekUlang('CEK_ULANG');

  const Tahap(this.kode);
  final String kode;

  /// Dikerjakan dengan jari di layar, bukan dibaca dari sensor.
  bool get diLayar => this == hitung || this == bola;

  static const tantangan = [goyang, hitung, bola, langkah];

  static Tahap dari(String kode) =>
      values.firstWhere((satu) => satu.kode == kode);
}

@immutable
class KeadaanDering {
  KeadaanDering.dariJson(Json json)
    : tahap = Tahap.dari(json['tahap'] as String),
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
