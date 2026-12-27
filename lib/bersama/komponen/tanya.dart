import 'package:flutter/material.dart';

import '../kaca/kaca.dart';
import '../tema.dart';
import 'tombol_utama.dart';

/// Pertanyaan ya atau tidak di atas kaca pekat. Menutup tanpa memilih berarti tidak.
Future<bool> tanya(
  BuildContext context, {
  required String judul,
  required String setuju,
  required String tolak,
}) async {
  final jawaban = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: tolak,
    barrierColor: Warna.tirai,
    transitionDuration: Durations.medium2,
    transitionBuilder: (context, masuk, _, child) =>
        FadeTransition(opacity: masuk, child: child),
    pageBuilder: (context, _, _) => SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.all(Jarak.sedang),
            child: Kaca(
              isi: Warna.isiKacaPekat,
              padding: const EdgeInsets.all(Jarak.tepi),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Jarak.sedang,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: Jarak.kecil),
                    child: Text(judul, style: Huruf.judul),
                  ),
                  TombolUtama(
                    teks: setuju,
                    saatDitekan: () => Navigator.of(context).pop(true),
                  ),
                  Kaca(
                    sudut: Jarak.tinggiTombol / 2,
                    saatDiketuk: () => Navigator.of(context).pop(false),
                    child: SizedBox(
                      height: Jarak.tinggiTombol,
                      child: Center(child: Text(tolak, style: Huruf.tombol)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return jawaban ?? false;
}
