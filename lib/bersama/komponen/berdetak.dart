import 'dart:async';

import 'package:flutter/material.dart';

/// Membangun ulang isinya setiap detik, untuk jam dan hitungan mundur.
class Berdetak extends StatefulWidget {
  const Berdetak({required this.isi, super.key});

  final Widget Function(DateTime sekarang) isi;

  @override
  State<Berdetak> createState() => _BerdetakState();
}

class _BerdetakState extends State<Berdetak> {
  late final Timer _detak;

  @override
  void initState() {
    super.initState();
    _detak = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _detak.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.isi(DateTime.now());
}
