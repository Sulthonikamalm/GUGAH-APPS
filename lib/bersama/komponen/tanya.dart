import 'package:flutter/material.dart';

import '../kaca/kaca.dart';
import '../tema.dart';
import 'tombol_utama.dart';

/// Panel kaca pekat yang naik dari bawah layar.
Future<T?> bukaPanel<T>(BuildContext context, Widget Function() isi) =>
    showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Warna.tirai,
      transitionDuration: Durations.medium2,
      transitionBuilder: (context, masuk, _, child) =>
          FadeTransition(opacity: masuk, child: child),
      pageBuilder: (_, _, _) => SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            type: MaterialType.transparency,
            child: Padding(
              padding: const EdgeInsets.all(Jarak.sedang),
              child: Kaca(
                isi: Warna.isiKacaPekat,
                padding: const EdgeInsets.all(Jarak.tepi),
                child: isi(),
              ),
            ),
          ),
        ),
      ),
    );

/// Pertanyaan ya atau tidak. Menutup tanpa memilih berarti tidak.
Future<bool> tanya(
  BuildContext context, {
  required String judul,
  required String setuju,
  required String tolak,
}) async {
  final jawaban = await bukaPanel<bool>(
    context,
    () => Column(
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
        TombolUtama(
          teks: tolak,
          saatDitekan: () => Navigator.of(context).pop(false),
          isi: Warna.isiKacaTahan,
          warnaTeks: Warna.teks,
        ),
      ],
    ),
  );
  return jawaban ?? false;
}
