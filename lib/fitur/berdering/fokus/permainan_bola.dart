import 'dart:math';
import 'dart:ui';

/// Satu bola yang terus berpindah. Makin banyak yang kena, makin kecil dan cepat.
class PermainanBola {
  PermainanBola(this._acak);

  static const _jari = (awal: 46.0, akhir: 30.0);
  static const _laju = (awal: 130.0, akhir: 330.0);
  static const _umur = (awal: 4.0, akhir: 2.6);

  /// Setelah bola ini tingkat kesulitannya tidak naik lagi.
  static const _bolaTersulit = 10;

  /// Ujung jari menutupi bolanya, jadi meleset sedikit masih dihitung kena.
  static const _kelonggaran = 8.0;
  static const _belokan = 2.4;

  /// Pencarian letak yang jauh dibatasi, karena di bidang sempit letak itu bisa tidak ada.
  static const _percobaan = 12;

  final Random _acak;
  Size _arena = Size.zero;
  Offset _letak = Offset.zero;
  double _arah = 0;
  double _usia = 0;
  double _kesulitan = 0;

  Offset get letak => _letak;
  double get jari => lerpDouble(_jari.awal, _jari.akhir, _kesulitan)!;

  /// Sisa waktu bola ini, dari 1 sampai 0.
  double get sisa => max(0, 1 - _usia / _batasUsia);
  double get _batasUsia => lerpDouble(_umur.awal, _umur.akhir, _kesulitan)!;

  /// Memunculkan bola baru, jauh dari letak bola sebelumnya.
  void lempar(Size arena, int sudahKena) {
    _kesulitan = min(1, sudahKena / _bolaTersulit);
    final lama = _letak;
    _arena = arena;
    _usia = 0;
    _arah = _acak.nextDouble() * 2 * pi;
    for (var i = 0; i < _percobaan; i++) {
      _letak = _diArena(
        Offset(
          _acak.nextDouble() * arena.width,
          _acak.nextDouble() * arena.height,
        ),
      );
      if ((_letak - lama).distance > arena.shortestSide / 3) return;
    }
  }

  Offset _diArena(Offset titik) => Offset(
    titik.dx.clamp(jari, max(jari, _arena.width - jari)),
    titik.dy.clamp(jari, max(jari, _arena.height - jari)),
  );

  /// Memajukan bola. Hasil benar berarti waktunya habis sebelum kena.
  bool maju(double detik) {
    _usia += detik;
    _arah += sin(_usia * 3) * _belokan * detik;
    final laju = lerpDouble(_laju.awal, _laju.akhir, _kesulitan)!;
    final baru = _letak + Offset.fromDirection(_arah, laju * detik);
    _letak = _diArena(baru);
    if (_letak.dx != baru.dx) _arah = pi - _arah;
    if (_letak.dy != baru.dy) _arah = -_arah;
    return _usia >= _batasUsia;
  }

  /// Ketukan maupun tebasan dari [dari] ke [ke] yang melewati bola.
  bool kena(Offset dari, Offset ke) {
    final garis = ke - dari;
    final panjang = garis.distanceSquared;
    final bagian = panjang == 0
        ? 0.0
        : ((_letak - dari).dx * garis.dx + (_letak - dari).dy * garis.dy) /
              panjang;
    final terdekat = dari + garis * bagian.clamp(0.0, 1.0);
    return (terdekat - _letak).distance <= jari + _kelonggaran;
  }
}
