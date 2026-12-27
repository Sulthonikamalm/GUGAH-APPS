import 'dart:math';

import '../../bersama/kendali.dart';
import '../../jembatan/jembatan.dart';
import '../../jembatan/model.dart';

sealed class KeadaanGetaran {
  const KeadaanGetaran();
}

class GetaranMemuat extends KeadaanGetaran {
  const GetaranMemuat();
}

class GetaranGagal extends KeadaanGetaran {
  const GetaranGagal(this.kode);

  final KodeKesalahan kode;
}

class GetaranSiap extends KeadaanGetaran {
  const GetaranSiap(this.hentakan);

  final List<Hentakan> hentakan;

  int get terpanjangMs =>
      hentakan.fold(0, (paling, satu) => max(paling, satu.durasiMs));

  double porsiGetar(int putaranMs) =>
      hentakan.fold(0, (jumlah, satu) => jumlah + satu.durasiMs) / putaranMs;
}

/// Memegang pengaturan getar yang sedang dicoba untuk satu nada.
class KendaliGetaran extends Kendali {
  KendaliGetaran(this._jembatan, this.nada, this._pengaturan);

  final Jembatan _jembatan;
  final Nada nada;
  PengaturanGetar _pengaturan;
  KeadaanGetaran _keadaan = const GetaranMemuat();
  bool _berbunyi = false;
  int _permintaan = 0;

  PengaturanGetar get pengaturan => _pengaturan;
  KeadaanGetaran get keadaan => _keadaan;
  bool get berbunyi => _berbunyi;

  Future<void> ubah(PengaturanGetar baru) async {
    _pengaturan = baru;
    notifyListeners();
    await Future.wait([susun(), if (_berbunyi) _putar()]);
  }

  Future<void> susun() async {
    // Penggeser bisa meminta beberapa kali, jadi hanya jawaban terakhir yang dipakai.
    final permintaan = ++_permintaan;
    KeadaanGetaran hasil;
    try {
      hasil = GetaranSiap(await _jembatan.susunPola(nada.id, _pengaturan));
    } on KesalahanJembatan catch (salah) {
      hasil = GetaranGagal(salah.kode);
    }
    if (permintaan != _permintaan) return;
    _keadaan = hasil;
    notifyListeners();
  }

  Future<void> cobaAtauBerhenti() async {
    if (_berbunyi) return berhenti();
    _berbunyi = true;
    notifyListeners();
    await _putar();
  }

  Future<void> berhenti() async {
    if (!_berbunyi) return;
    _berbunyi = false;
    notifyListeners();
    await _perintahkan(_jembatan.hentikanPratinjau);
  }

  Future<void> _putar() =>
      _perintahkan(() => _jembatan.mulaiPratinjau(nada.id, _pengaturan));

  Future<void> _perintahkan(Future<void> Function() perintah) async {
    try {
      await perintah();
    } on KesalahanJembatan catch (salah) {
      _berbunyi = false;
      _keadaan = GetaranGagal(salah.kode);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    berhenti();
    super.dispose();
  }
}
