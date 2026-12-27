import 'dart:async';

import '../../bersama/kendali.dart';
import '../../jembatan/jembatan.dart';
import '../../jembatan/model.dart';

/// Meneruskan keadaan dering dari Kotlin. Tidak pernah memutuskan perpindahan tahap.
class KendaliBerdering extends Kendali {
  KendaliBerdering(this._jembatan);

  static const lamaJalanDarurat = Duration(seconds: 60);
  static const lamaMenjawab = Duration(seconds: 3);

  final Jembatan _jembatan;
  StreamSubscription<KeadaanDering?>? _langganan;
  KeadaanDering? _keadaan;
  DateTime? _tenggat;
  KodeKesalahan? _kesalahan;

  /// Kosong berarti tidak ada sesi yang berjalan.
  KeadaanDering? get keadaan => _keadaan;

  /// Akhir hitungan mundur tahap ini, bila ada.
  DateTime? get tenggat => _tenggat;
  KodeKesalahan? get kesalahan => _kesalahan;

  void pantau() {
    _langganan = _jembatan.pantauDering().listen((keadaan) {
      final sisa = keadaan?.sisaDetik;
      _keadaan = keadaan;
      _tenggat = sisa == null
          ? null
          : DateTime.now().add(Duration(seconds: sisa));
      _kesalahan = null;
      notifyListeners();
    });
  }

  Future<void> pakaiJalanDarurat() => _kirim(_jembatan.pakaiJalanDarurat);

  Future<void> jawabCekUlang() => _kirim(_jembatan.jawabCekUlang);

  Future<void> laporkanTantangan({required bool benar}) =>
      _kirim(() => _jembatan.laporkanTantangan(benar: benar));

  Future<void> _kirim(Future<void> Function() perintah) async {
    try {
      await perintah();
    } on KesalahanJembatan catch (salah) {
      _kesalahan = salah.kode;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }
}
