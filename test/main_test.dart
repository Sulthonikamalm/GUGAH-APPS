import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gugah/main.dart';

void main() {
  testWidgets('halaman pembuka menampilkan nama aplikasi bertema gelap', (
    penguji,
  ) async {
    await penguji.pumpWidget(const AplikasiGugah());

    final nama = find.text(AplikasiGugah.nama);
    expect(nama, findsOneWidget);
    expect(Theme.of(penguji.element(nama)).brightness, Brightness.dark);
  });
}
