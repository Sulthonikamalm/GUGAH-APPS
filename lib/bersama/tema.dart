import 'package:flutter/material.dart';

/// Satu-satunya sumber warna. Aksennya kuning fajar di atas malam.
abstract final class Warna {
  static const latar = Color(0xFF0C0E13);
  static const kartu = Color(0xFF171A22);
  static const kartuTerang = Color(0xFF232733);
  static const garis = Color(0xFF2E3340);
  static const teks = Color(0xFFF5F2EA);
  static const teksRedup = Color(0xFFA7ADBB);
  static const aksen = Color(0xFFFFB648);
  static const aksenRedup = Color(0xFF6B4A14);
  static const diAtasAksen = Color(0xFF241600);
}

abstract final class Jarak {
  static const kecil = 8.0;
  static const sedang = 16.0;
  static const besar = 24.0;
  static const raksasa = 40.0;
  static const bidangSentuh = 56.0;
  static const lengkung = 20.0;
}

abstract final class Huruf {
  static const _angkaSejajar = [FontFeature.tabularFigures()];

  static const jamBerdering = TextStyle(
    fontSize: 112,
    height: 1,
    fontWeight: FontWeight.w300,
    color: Warna.teks,
    fontFeatures: _angkaSejajar,
  );
  static const jamKartu = TextStyle(
    fontSize: 52,
    height: 1.05,
    fontWeight: FontWeight.w400,
    color: Warna.teks,
    fontFeatures: _angkaSejajar,
  );
  static const jamPemilih = TextStyle(
    fontSize: 60,
    height: 1,
    fontWeight: FontWeight.w400,
    color: Warna.teks,
    fontFeatures: _angkaSejajar,
  );
  static const judulLayar = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: Warna.teks,
  );
  static const judul = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: Warna.teks,
  );
  static const isi = TextStyle(fontSize: 16, color: Warna.teks);
  static const keterangan = TextStyle(fontSize: 14, color: Warna.teksRedup);
  static const tombol = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
}

ThemeData temaGugah() {
  const skema = ColorScheme.dark(
    primary: Warna.aksen,
    onPrimary: Warna.diAtasAksen,
    secondary: Warna.aksen,
    onSecondary: Warna.diAtasAksen,
    surface: Warna.latar,
    onSurface: Warna.teks,
    onSurfaceVariant: Warna.teksRedup,
    outline: Warna.garis,
  );
  final bentuk = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Jarak.lengkung),
  );
  return ThemeData(
    colorScheme: skema,
    scaffoldBackgroundColor: Warna.latar,
    appBarTheme: const AppBarTheme(
      backgroundColor: Warna.latar,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: Huruf.judul,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Warna.kartu,
      shape: bentuk,
      titleTextStyle: Huruf.judul,
      contentTextStyle: Huruf.isi,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Warna.kartu,
      showDragHandle: true,
      dragHandleColor: Warna.teksRedup,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Warna.kartuTerang,
      contentTextStyle: Huruf.isi,
      behavior: SnackBarBehavior.floating,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(Jarak.bidangSentuh),
        textStyle: Huruf.tombol,
        shape: bentuk,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(Jarak.bidangSentuh, Jarak.bidangSentuh),
        textStyle: Huruf.tombol,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Warna.kartu,
      contentPadding: const EdgeInsets.all(Jarak.sedang + 2),
      hintStyle: Huruf.isi.copyWith(color: Warna.teksRedup),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Jarak.lengkung),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
