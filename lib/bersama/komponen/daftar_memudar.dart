import 'package:flutter/material.dart';

import '../tema.dart';

/// Melarutkan tepi bawah daftar, supaya isinya tidak terpotong kasar di dekat tombol.
class DaftarMemudar extends StatelessWidget {
  const DaftarMemudar({required this.child, this.tertutup = 0, super.key});

  static const _panjang = Jarak.raksasa;

  final Widget child;

  /// Tinggi bagian bawah yang sepenuhnya hilang karena ditempati tombol.
  final double tertutup;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (bidang) => LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: const [Colors.transparent, Colors.black],
      stops: [tertutup / bidang.height, (tertutup + _panjang) / bidang.height],
    ).createShader(bidang),
    child: child,
  );
}
