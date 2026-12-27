import 'package:flutter/foundation.dart';

import '../../jembatan/jembatan.dart';
import '../../jembatan/model.dart';

sealed class KeadaanAlarm {
  const KeadaanAlarm();
}

class AlarmMemuat extends KeadaanAlarm {
  const AlarmMemuat();
}

class AlarmGagal extends KeadaanAlarm {
  const AlarmGagal(this.kode);

  final KodeKesalahan kode;
}

class AlarmSiap extends KeadaanAlarm {
  const AlarmSiap({
    required this.daftarAlarm,
    required this.daftarNada,
    required this.syaratKurang,
    required this.berikutnya,
  });

  final List<Alarm> daftarAlarm;
  final List<Nada> daftarNada;
  final List<HasilPeriksa> syaratKurang;
  final JadwalBerikutnya? berikutnya;

  Nada nadaUntuk(String idNada) => daftarNada.firstWhere(
    (nada) => nada.id == idNada,
    orElse: () => daftarNada.firstWhere((nada) => nada.id == idNadaCadangan),
  );
}

/// Memegang daftar alarm, nada, dan syarat yang ditampilkan layar alarm.
class KendaliAlarm extends ChangeNotifier {
  KendaliAlarm(this._jembatan);

  final Jembatan _jembatan;
  KeadaanAlarm _keadaan = const AlarmMemuat();
  bool _dibuang = false;

  KeadaanAlarm get keadaan => _keadaan;

  Future<void> muat() async {
    try {
      final daftarAlarm = await _jembatan.ambilSemuaAlarm();
      final daftarNada = await _jembatan.ambilSemuaNada();
      final syarat = await _jembatan.periksaKesiapan();
      final berikutnya = await _jembatan.ambilJadwalBerikutnya();
      _ubah(
        AlarmSiap(
          daftarAlarm: daftarAlarm,
          daftarNada: daftarNada,
          berikutnya: berikutnya,
          syaratKurang: [
            for (final satu in syarat)
              if (!satu.terpenuhi) satu,
          ],
        ),
      );
    } on KesalahanJembatan catch (salah) {
      _ubah(AlarmGagal(salah.kode));
    }
  }

  /// Hasil kosong berarti berhasil.
  Future<KodeKesalahan?> simpan(Alarm alarm) =>
      _kerjakanLaluMuat(() => _jembatan.simpanAlarm(alarm));

  /// Hasil kosong berarti berhasil.
  Future<KodeKesalahan?> hapus(String id) =>
      _kerjakanLaluMuat(() => _jembatan.hapusAlarm(id));

  /// Menambah lagu dari HP. Hasilnya nada baru, atau kode kesalahan, atau kosong saat batal.
  Future<(Nada?, KodeKesalahan?)> pilihNada() async {
    try {
      final nada = await _jembatan.pilihNada();
      if (nada != null) await muat();
      return (nada, null);
    } on KesalahanJembatan catch (salah) {
      return (null, salah.kode);
    }
  }

  Future<KodeKesalahan?> dengarkan(String idNada, PengaturanGetar getar) =>
      _kerjakan(() => _jembatan.mulaiPratinjau(idNada, getar));

  Future<KodeKesalahan?> berhentiMendengarkan() =>
      _kerjakan(_jembatan.hentikanPratinjau);

  Future<KodeKesalahan?> bukaPengaturan(JenisSyarat jenis) =>
      _kerjakan(() => _jembatan.bukaPengaturan(jenis));

  Future<KodeKesalahan?> _kerjakanLaluMuat(
    Future<void> Function() tugas,
  ) async {
    final kesalahan = await _kerjakan(tugas);
    await muat();
    return kesalahan;
  }

  Future<KodeKesalahan?> _kerjakan(Future<void> Function() tugas) async {
    try {
      await tugas();
      return null;
    } on KesalahanJembatan catch (salah) {
      return salah.kode;
    }
  }

  void _ubah(KeadaanAlarm keadaan) {
    if (_dibuang) return;
    _keadaan = keadaan;
    notifyListeners();
  }

  @override
  void dispose() {
    _dibuang = true;
    super.dispose();
  }
}
