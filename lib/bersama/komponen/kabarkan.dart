import 'package:flutter/material.dart';

/// Pesan baru langsung menggantikan yang lama, supaya tidak mengantre.
void kabarkan(BuildContext context, String pesan) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
