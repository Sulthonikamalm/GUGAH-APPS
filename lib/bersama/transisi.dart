import 'package:flutter/material.dart';

/// Layar lama larut lebih dulu, baru layar baru muncul. Langit di belakangnya tetap diam.
class TransisiLarut extends PageTransitionsBuilder {
  const TransisiLarut();

  static final _muncul = CurveTween(
    curve: const Interval(0.35, 1, curve: Curves.easeOut),
  );
  static final _larut = Tween<double>(
    begin: 1,
    end: 0,
  ).chain(CurveTween(curve: const Interval(0, 0.35)));
  static final _membesar = Tween<double>(
    begin: 0.97,
    end: 1,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  @override
  Widget buildTransitions<T>(
    PageRoute<T> rute,
    BuildContext context,
    Animation<double> masuk,
    Animation<double> tertutup,
    Widget child,
  ) => FadeTransition(
    opacity: tertutup.drive(_larut),
    child: FadeTransition(
      opacity: masuk.drive(_muncul),
      child: ScaleTransition(scale: masuk.drive(_membesar), child: child),
    ),
  );
}
