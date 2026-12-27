import 'package:flutter/material.dart';

import '../../jembatan/model.dart';
import '../teks.dart';

void kabarkanKesalahan(BuildContext context, KodeKesalahan kode) =>
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(Teks.kesalahan(kode))));
