import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../jembatan/jembatan.dart';
import '../../jembatan/model.dart';

/// Meneruskan keadaan dering dari Kotlin. Tidak pernah memutuskan perpindahan tahap.
class KendaliBerdering extends ChangeNotifier {
  KendaliBerdering(this._jembatan);

  static const lamaJalanDarurat = Duration(seconds: 60);

  final Jembatan _jembatan;
  StreamSubscription<bool>? _langganan;
  bool _sedangBerdering = false;
  KodeKesalahan? _kesalahan;

  bool get sedangBerdering => _sedangBerdering;
  KodeKesalahan? get kesalahan => _kesalahan;

  void pantau() {
    _langganan = _jembatan.pantauDering().listen((berdering) {
      _sedangBerdering = berdering;
      _kesalahan = null;
      notifyListeners();
    });
  }

  Future<void> pakaiJalanDarurat() async {
    try {
      await _jembatan.pakaiJalanDarurat();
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
