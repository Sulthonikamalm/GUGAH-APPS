import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/jembatan/model.dart';

/// Contoh kontrak yang dibaca uji Dart dan uji Kotlin.
final contohData =
    jsonDecode(File('uji/contoh_data.json').readAsStringSync()) as Json;

/// Meniru pemilik yang pindah ke aplikasi lain lalu kembali.
Future<void> tinggalkanSebentar(WidgetTester penguji) async {
  for (final keadaan in const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    penguji.binding.handleAppLifecycleStateChanged(keadaan);
  }
  await penguji.pumpAndSettle();
}

/// Pengganti sisi Kotlin. Mencatat setiap panggilan dan menjawab dari [jawaban].
class JembatanTiruan {
  JembatanTiruan() {
    _pengirim.setMockMethodCallHandler(_perintah, (panggilan) async {
      panggilanMasuk.add(panggilan);
      final jawab = jawaban[panggilan.method];
      if (jawab is KodeKesalahan) throw PlatformException(code: jawab.kode);
      return jawab;
    });
    _pengirim.setMockStreamHandler(
      _dering,
      MockStreamHandler.inline(
        onListen: (_, saluran) {
          _saluran = saluran;
          saluran.success(null);
        },
      ),
    );
    addTearDown(() {
      _pengirim
        ..setMockMethodCallHandler(_perintah, null)
        ..setMockStreamHandler(_dering, null);
    });
  }

  static const _perintah = MethodChannel('gugah/perintah');
  static const _dering = EventChannel('gugah/dering');
  static final _pengirim =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late MockStreamHandlerEventSink _saluran;
  final panggilanMasuk = <MethodCall>[];

  /// Isi dengan [KodeKesalahan] untuk meniru penolakan dari Kotlin.
  final jawaban = <String, Object?>{
    'ambilSemuaAlarm': jsonEncode(contohData['alarm']),
    'ambilSemuaNada': jsonEncode(contohData['nada']),
    'periksaKesiapan': '[]',
    'susunPola': jsonEncode(contohData['hentakan']),
    'simpanAlarm': jsonEncode((contohData['alarm'] as List).first),
  };

  /// Tahap kosong berarti sesi selesai.
  void siarkanDering(
    String? tahap, {
    int hitungan = 0,
    int target = 0,
    int? sisaDetik,
    String catatan = '',
  }) => _saluran.success(
    tahap == null
        ? null
        : jsonEncode({
            'tahap': tahap,
            'hitungan': hitungan,
            'target': target,
            'sisaDetik': sisaDetik,
            'catatan': catatan,
          }),
  );

  Json isiTerakhir(String perintah) =>
      jsonDecode(
            panggilanMasuk
                    .lastWhere((satu) => satu.method == perintah)
                    .arguments
                as String,
          )
          as Json;

  bool dipanggil(String perintah) =>
      panggilanMasuk.any((satu) => satu.method == perintah);
}
