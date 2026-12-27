import 'package:flutter/foundation.dart';

/// Dasar semua kendali. Tugas yang baru selesai setelah layarnya ditutup tidak mengabarkan apa pun.
abstract class Kendali extends ChangeNotifier {
  bool _dibuang = false;

  @override
  void notifyListeners() {
    if (!_dibuang) super.notifyListeners();
  }

  @override
  void dispose() {
    _dibuang = true;
    super.dispose();
  }
}
