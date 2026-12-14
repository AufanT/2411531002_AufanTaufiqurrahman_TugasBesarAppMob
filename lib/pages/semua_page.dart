import 'package:flutter/material.dart';

import '../models/media.dart';
import '../widgets/media_grid.dart';

/// Halaman "Semua ›": satu kategori dalam grid penuh.
class SemuaPage extends StatelessWidget {
  final String judul;
  final Future<List<Media>> Function() ambil;

  const SemuaPage({super.key, required this.judul, required this.ambil});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: MediaGrid(load: ambil),
    );
  }
}
