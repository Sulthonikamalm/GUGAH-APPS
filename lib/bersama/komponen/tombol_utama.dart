import 'package:flutter/material.dart';

class TombolUtama extends StatelessWidget {
  const TombolUtama({
    required this.teks,
    required this.saatDitekan,
    this.ikon,
    super.key,
  });

  final String teks;
  final VoidCallback? saatDitekan;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: saatDitekan,
    icon: ikon == null ? null : Icon(ikon),
    label: Text(teks),
  );
}
