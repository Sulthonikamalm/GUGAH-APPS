import 'package:flutter/material.dart';

import 'transisi.dart';

/// Palet langit menjelang fajar: tinta dan petrol, dengan satu aksen jingga ufuk.
/// Warna langitnya sendiri berada di `shaders/kaca.frag`.
abstract final class Warna {
  static const teks = Color(0xFFF3F7F4);
  static const teksRedup = Color(0xFFBCCDCB);
  static const aksen = Color(0xFFFFB98A);
  static const diAtasAksen = Color(0xFF2B1105);

  static const isiKaca = Color(0x52081A1F);
  static const isiKacaPekat = Color(0xE80A1A1F);
  static const isiKacaTahan = Color(0xA6081A1F);
  static const isiAksen = Color(0xF5FFE2CB);
  static const bayangan = Color(0x59000000);
  static const garisHalus = Color(0x1FFFFFFF);
  static const tirai = Color(0x99020508);

  static const jalurSakelar = Color(0x66020A0D);
  static const tepiSakelar = Color(0x8CE6F2EF);
  static const kilapAngka = Color(0xB3FFFFFF);

  static const cairanAksen = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFCDA6), Color(0xFFFF9F63)],
  );
  static const angkaKaca = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), Color(0xFFC9DCD8)],
  );

  /// Pengganti saat HP tidak mendukung shader.
  static const langitPolos = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF03060A), Color(0xFF0B2A31)],
  );
  static const kacaPolos = Color(0xFF14323A);
}

abstract final class Jarak {
  static const kecil = 8.0;
  static const sedang = 16.0;
  static const tepi = 24.0;
  static const besar = 32.0;
  static const raksasa = 56.0;
  static const bidangSentuh = 56.0;
  static const tinggiTombol = 64.0;
  static const lengkung = 28.0;
}

abstract final class Huruf {
  static const _keluarga = 'Roboto';

  static const pernyataan = TextStyle(
    fontFamily: _keluarga,
    fontSize: 34,
    height: 1.18,
    letterSpacing: -0.6,
    fontWeight: FontWeight.w300,
    color: Warna.teks,
  );
  static const judul = TextStyle(
    fontFamily: _keluarga,
    fontSize: 19,
    letterSpacing: -0.1,
    fontWeight: FontWeight.w500,
    color: Warna.teks,
  );

  /// Nilai yang sedang berlaku, di ujung kanan judulnya.
  static final nilai = judul.copyWith(color: Warna.aksen);
  static const isi = TextStyle(
    fontFamily: _keluarga,
    fontSize: 17,
    height: 1.35,
    color: Warna.teks,
  );
  static const keterangan = TextStyle(
    fontFamily: _keluarga,
    fontSize: 15,
    height: 1.35,
    color: Warna.teksRedup,
  );
  static const catatan = TextStyle(
    fontFamily: _keluarga,
    fontSize: 21,
    height: 1.4,
    color: Warna.teks,
  );
  static const tombol = TextStyle(
    fontFamily: _keluarga,
    fontSize: 18,
    letterSpacing: -0.1,
    fontWeight: FontWeight.w600,
    color: Warna.teks,
  );
}

ThemeData temaGugah() => ThemeData(
  brightness: Brightness.dark,
  colorScheme: const ColorScheme.dark(
    primary: Warna.aksen,
    onPrimary: Warna.diAtasAksen,
    surface: Colors.transparent,
    onSurface: Warna.teks,
  ),
  scaffoldBackgroundColor: Colors.transparent,
  canvasColor: Colors.transparent,
  textSelectionTheme: const TextSelectionThemeData(cursorColor: Warna.aksen),
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: {TargetPlatform.android: TransisiLarut()},
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: Warna.isiKacaPekat,
    contentTextStyle: Huruf.isi,
    behavior: SnackBarBehavior.floating,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Jarak.lengkung),
      side: const BorderSide(color: Warna.garisHalus),
    ),
  ),
);
