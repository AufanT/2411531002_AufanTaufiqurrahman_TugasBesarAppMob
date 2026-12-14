import 'dart:async';

import 'package:flutter/material.dart';

import '../models/media.dart';
import '../services/tmdb_service.dart';
import '../widgets/poster.dart';

/// Pencarian film dan series. Request dikirim 500 ms setelah berhenti mengetik.
class CariPage extends StatefulWidget {
  final TmdbService service;

  const CariPage({super.key, required this.service});

  @override
  State<CariPage> createState() => _CariPageState();
}

class _CariPageState extends State<CariPage> {
  Timer? _debounce;
  String _kataKunci = ''; // teks terbaru, sudah di-trim
  bool _loading = false;
  String? _error;
  List<Media> _hasil = [];

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String teks) {
    final kataKunci = teks.trim();
    // Hanya menambah spasi di tepi: tidak perlu mencari ulang.
    if (kataKunci == _kataKunci) return;

    _debounce?.cancel(); // hitungan 500 ms diulang dari awal
    setState(() {
      _kataKunci = kataKunci;
      _loading = kataKunci.isNotEmpty;
      _error = null;
      _hasil = [];
    });
    if (kataKunci.isNotEmpty) {
      _debounce = Timer(
        const Duration(milliseconds: 500),
        () => _cari(kataKunci),
      );
    }
  }

  Future<void> _cari(String kataKunci) async {
    var hasil = <Media>[];
    String? error;
    try {
      hasil = await widget.service.search(kataKunci);
    } catch (e) {
      error = '$e';
    }
    // Jawaban lama, baik data maupun error, dibuang kalau kata kunci sudah
    // berubah selama menunggu.
    if (!mounted || kataKunci != _kataKunci) return;
    setState(() {
      _loading = false;
      _error = error;
      _hasil = hasil;
    });
  }

  // Tanpa debounce: pengguna sudah menekan tombol.
  void _cobaLagi() {
    setState(() {
      _loading = true;
      _error = null;
    });
    _cari(_kataKunci);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cari')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              onChanged: _onChanged,
              // Tap di luar menutup keyboard, supaya tidak terbawa ke detail
              // atau menu lain.
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Judul film atau series',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(child: _isi()),
        ],
      ),
    );
  }

  // Lima keadaan: belum mengetik, loading, error, kosong, hasil.
  Widget _isi() {
    if (_kataKunci.isEmpty) {
      return _pesan('Ketik judul film, series, atau anime.');
    }
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return _pesan(
        _error!,
        FilledButton(onPressed: _cobaLagi, child: const Text('Coba lagi')),
      );
    }
    if (_hasil.isEmpty) return _pesan('Tidak ada hasil untuk "$_kataKunci".');

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 150,
        childAspectRatio: 2 / 3, // rasio poster TMDB
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _hasil.length,
      itemBuilder: (context, index) {
        final media = _hasil[index];
        // Tanpa Hero. Tekan lama ditangani oleh Poster sendiri.
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => bukaDetail(context, media),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Poster(media: media),
          ),
        );
      },
    );
  }

  // Bisa digulir supaya tidak overflow saat keyboard terbuka.
  Widget _pesan(String teks, [Widget? tombol]) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(teks, textAlign: TextAlign.center),
          if (tombol != null) ...[const SizedBox(height: 16), tombol],
        ],
      ),
    ),
  );
}
