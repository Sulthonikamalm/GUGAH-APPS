import 'dart:convert';

import 'package:flutter/services.dart';

import 'model.dart';

class KesalahanJembatan implements Exception {
  const KesalahanJembatan(this.kode);

  final KodeKesalahan kode;
}

/// Satu-satunya pemanggil channel ke Kotlin.
class Jembatan {
  static const _perintah = MethodChannel('gugah/perintah');
  static const _dering = EventChannel('gugah/dering');

  Future<List<Alarm>> ambilSemuaAlarm() =>
      _mintaDaftar('ambilSemuaAlarm', Alarm.dariJson);

  /// Kosong berarti tidak ada alarm yang aktif.
  Future<JadwalBerikutnya?> ambilJadwalBerikutnya() async {
    final hasil = await _minta('ambilJadwalBerikutnya');
    return hasil == null
        ? null
        : JadwalBerikutnya.dariJson(jsonDecode(hasil) as Json);
  }

  Future<Alarm> simpanAlarm(Alarm alarm) async {
    final hasil = await _minta('simpanAlarm', jsonEncode(alarm.keJson()));
    return Alarm.dariJson(jsonDecode(hasil!) as Json);
  }

  Future<void> hapusAlarm(String id) => _minta('hapusAlarm', id);

  Future<List<Nada>> ambilSemuaNada() =>
      _mintaDaftar('ambilSemuaNada', Nada.dariJson);

  /// Kosong saat pemilik membatalkan pemilihan.
  Future<Nada?> pilihNada() async {
    final hasil = await _minta('pilihNada');
    return hasil == null ? null : Nada.dariJson(jsonDecode(hasil) as Json);
  }

  Future<void> mulaiPratinjau(String idNada) =>
      _minta('mulaiPratinjau', idNada);

  Future<void> hentikanPratinjau() => _minta('hentikanPratinjau');

  Future<void> pakaiJalanDarurat() => _minta('pakaiJalanDarurat');

  Future<List<HasilPeriksa>> periksaKesiapan() =>
      _mintaDaftar('periksaKesiapan', HasilPeriksa.dariJson);

  Future<void> bukaPengaturan(JenisSyarat jenis) =>
      _minta('bukaPengaturan', jenis.kode);

  /// Kosong berarti tidak ada sesi dering yang berjalan.
  Stream<KeadaanDering?> pantauDering() => _dering.receiveBroadcastStream().map(
    (isi) => isi == null
        ? null
        : KeadaanDering.dariJson(jsonDecode(isi as String) as Json),
  );

  Future<List<T>> _mintaDaftar<T>(
    String nama,
    T Function(Json) dariJson,
  ) async => [
    for (final satu in jsonDecode((await _minta(nama))!) as List)
      dariJson(satu as Json),
  ];

  Future<String?> _minta(String nama, [String? isi]) async {
    try {
      return await _perintah.invokeMethod<String>(nama, isi);
    } on PlatformException catch (salah) {
      throw KesalahanJembatan(KodeKesalahan.dari(salah.code));
    }
  }
}
