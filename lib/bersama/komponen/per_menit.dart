import 'dart:async';

import 'package:flutter/material.dart';

/// Membangun ulang isinya setiap kali menit berganti.
class PerMenit extends StatefulWidget {
  const PerMenit({required this.isi, super.key});

  final Widget Function(DateTime sekarang) isi;

  @override
  State<PerMenit> createState() => _PerMenitState();
}

class _PerMenitState extends State<PerMenit> {
  late final Timer _detak;
  int _menit = DateTime.now().minute;

  @override
  void initState() {
    super.initState();
    _detak = Timer.periodic(const Duration(seconds: 1), (_) {
      final menit = DateTime.now().minute;
      if (menit != _menit) setState(() => _menit = menit);
    });
  }

  @override
  void dispose() {
    _detak.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.isi(DateTime.now());
}
