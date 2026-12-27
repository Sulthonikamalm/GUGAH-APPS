import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../tema.dart';
import 'langit.dart';

/// Panel kaca cair. Bila [saatDiketuk] diisi, kaca ikut mengembang saat ditekan.
class Kaca extends StatefulWidget {
  const Kaca({
    required this.child,
    this.saatDiketuk,
    this.isi = Warna.isiKaca,
    this.sudut = Jarak.lengkung,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final Widget child;
  final VoidCallback? saatDiketuk;
  final Color isi;
  final double sudut;
  final EdgeInsets padding;

  @override
  State<Kaca> createState() => _KacaState();
}

class _KacaState extends State<Kaca> {
  bool _ditekan = false;

  void _tekan(bool ditekan) => setState(() => _ditekan = ditekan);

  @override
  Widget build(BuildContext context) {
    final saatDiketuk = widget.saatDiketuk;
    final panel = _LukisanKaca(
      langit: Langit.dari(context),
      bergerak: Listenable.merge([
        Scrollable.maybeOf(context)?.position,
        ModalRoute.of(context)?.animation,
      ]),
      layar: MediaQuery.sizeOf(context),
      rasio: MediaQuery.devicePixelRatioOf(context),
      isi: widget.isi,
      sudut: widget.sudut,
      child: Padding(padding: widget.padding, child: widget.child),
    );
    if (saatDiketuk == null) return panel;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _tekan(true),
        onTapCancel: () => _tekan(false),
        onTapUp: (_) => _tekan(false),
        onTap: () {
          HapticFeedback.selectionClick();
          saatDiketuk();
        },
        child: AnimatedScale(
          scale: _ditekan ? 1.025 : 1,
          duration: _ditekan ? Durations.short2 : Durations.medium4,
          curve: _ditekan ? Curves.easeOut : Curves.elasticOut,
          child: panel,
        ),
      ),
    );
  }
}

class _LukisanKaca extends SingleChildRenderObjectWidget {
  const _LukisanKaca({
    required this.langit,
    required this.bergerak,
    required this.layar,
    required this.rasio,
    required this.isi,
    required this.sudut,
    required super.child,
  });

  final Langit langit;
  final Listenable bergerak;
  final Size layar;
  final double rasio;
  final Color isi;
  final double sudut;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderKaca(this);

  @override
  void updateRenderObject(BuildContext context, _RenderKaca kotak) =>
      kotak.susunan = this;
}

class _RenderKaca extends RenderProxyBox {
  _RenderKaca(this._susunan)
    : _shader = _susunan.langit.program?.fragmentShader();

  static const _tebalTepi = 16.0;

  final FragmentShader? _shader;
  _LukisanKaca _susunan;

  set susunan(_LukisanKaca baru) {
    if (attached) _berhentiMengikuti();
    _susunan = baru;
    if (attached) _ikuti();
    markNeedsPaint();
  }

  // Bias dihitung dari letak di layar, jadi kaca dilukis ulang saat digulir atau langit berubah.
  void _ikuti() {
    _susunan.bergerak.addListener(markNeedsPaint);
    _susunan.langit.tinggiFajar.addListener(markNeedsPaint);
  }

  void _berhentiMengikuti() {
    _susunan.bergerak.removeListener(markNeedsPaint);
    _susunan.langit.tinggiFajar.removeListener(markNeedsPaint);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _ikuti();
  }

  @override
  void detach() {
    _berhentiMengikuti();
    super.detach();
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final sudut = min(_susunan.sudut, size.shortestSide / 2);
    final bentuk = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(sudut),
    );
    final cat = Paint();
    final shader = _shader;
    if (shader == null) {
      cat.color = Color.alphaBlend(_susunan.isi, Warna.kacaPolos);
    } else {
      isiShader(
        shader,
        layar: _susunan.layar,
        fajar: _susunan.langit.tinggiFajar.value,
        rasio: _susunan.rasio,
        asal: localToGlobal(Offset.zero),
        panel: size,
        sudut: sudut,
        tebal: min(_tebalTepi, size.shortestSide / 2),
        isi: _susunan.isi,
      );
      cat.shader = shader;
    }
    context.canvas
      ..save()
      ..translate(offset.dx, offset.dy)
      ..drawRRect(
        bentuk.shift(const Offset(0, 10)),
        Paint()
          ..color = Warna.bayangan
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );
    if (shader == null) {
      context.canvas.drawRRect(bentuk, cat);
    } else {
      context.canvas.drawRect(Offset.zero & size, cat);
    }
    context.canvas.restore();
    super.paint(context, offset);
  }
}
