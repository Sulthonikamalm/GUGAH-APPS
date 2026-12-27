import 'package:flutter/material.dart';

void main() => runApp(const AplikasiGugah());

class AplikasiGugah extends StatelessWidget {
  const AplikasiGugah({super.key});

  static const nama = 'Gugah';

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: nama,
    theme: ThemeData.dark(),
    home: const Scaffold(body: Center(child: Text(nama))),
  );
}
