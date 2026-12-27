import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../bersama/kaca/kaca.dart';
import '../../bersama/komponen/angka_cair.dart';
import '../../bersama/teks.dart';

/// Dua roda jam dan menit yang berputar di balik satu lensa kaca.
class PemilihJam extends StatelessWidget {
  const PemilihJam({
    required this.jam,
    required this.menit,
    required this.saatBerubah,
    super.key,
  });

  static const _tinggiLensa = 124.0;

  final int jam;
  final int menit;
  final void Function(int jam, int menit) saatBerubah;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _Roda.jarakAngka * 2.9,
    child: Stack(
      alignment: Alignment.center,
      children: [
        const Kaca(
          sudut: _tinggiLensa / 2,
          child: SizedBox(height: _tinggiLensa, width: double.infinity),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Roda(
              nama: Teks.jam,
              jumlah: 24,
              nilai: jam,
              saatBerubah: (baru) => saatBerubah(baru, menit),
            ),
            const AngkaCair('.', tinggi: _Roda.tinggiAngka),
            _Roda(
              nama: Teks.menit,
              jumlah: 60,
              nilai: menit,
              saatBerubah: (baru) => saatBerubah(jam, baru),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Roda extends StatefulWidget {
  const _Roda({
    required this.nama,
    required this.jumlah,
    required this.nilai,
    required this.saatBerubah,
  });

  static const tinggiAngka = 76.0;
  static const jarakAngka = 104.0;
  static const _lebar = 142.0;

  final String nama;
  final int jumlah;
  final int nilai;
  final ValueChanged<int> saatBerubah;

  @override
  State<_Roda> createState() => _RodaState();
}

class _RodaState extends State<_Roda> {
  late final _penggulir = FixedExtentScrollController(
    initialItem: widget.nilai,
  );

  @override
  void dispose() {
    _penggulir.dispose();
    super.dispose();
  }

  void _geser(int langkah) => _penggulir.animateToItem(
    _penggulir.selectedItem + langkah,
    duration: Durations.short4,
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.nama,
    value: '${widget.nilai}',
    increasedValue: '${(widget.nilai + 1) % widget.jumlah}',
    decreasedValue: '${(widget.nilai - 1) % widget.jumlah}',
    onIncrease: () => _geser(1),
    onDecrease: () => _geser(-1),
    excludeSemantics: true,
    child: SizedBox(
      width: _Roda._lebar,
      child: ListWheelScrollView.useDelegate(
        controller: _penggulir,
        itemExtent: _Roda.jarakAngka,
        physics: const FixedExtentScrollPhysics(),
        diameterRatio: 2.4,
        overAndUnderCenterOpacity: 0.32,
        onSelectedItemChanged: (urutan) {
          HapticFeedback.selectionClick();
          widget.saatBerubah(urutan % widget.jumlah);
        },
        childDelegate: ListWheelChildLoopingListDelegate(
          children: [
            for (var angka = 0; angka < widget.jumlah; angka++)
              Center(
                child: AngkaCair(
                  '$angka'.padLeft(2, '0'),
                  tinggi: _Roda.tinggiAngka,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
