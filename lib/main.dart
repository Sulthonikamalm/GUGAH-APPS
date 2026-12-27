import 'package:flutter/material.dart';

import 'aplikasi.dart';
import 'bersama/kaca/langit.dart';
import 'jembatan/jembatan.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final programKaca = await Langit.muatProgram();
  runApp(AplikasiGugah(jembatan: Jembatan(), programKaca: programKaca));
}
