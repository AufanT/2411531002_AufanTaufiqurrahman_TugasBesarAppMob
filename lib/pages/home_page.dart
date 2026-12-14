import 'dart:async';

import 'package:flutter/material.dart';

import '../models/media.dart';
import '../services/tmdb_service.dart';
import '../widgets/poster.dart';
import 'semua_page.dart';

/// Beranda: banner film unggulan, lalu baris Film, Series, dan Anime Populer.
class HomePage extends StatefulWidget {
  final TmdbService service;

  const HomePage({super.key, required this.service});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Satu Future per baris, supaya satu yang gagal tidak mengganggu yang lain.
  // Disimpan di sini karena _film dipakai banner dan baris Film.
  late Future<List<Media>> _film;
  late Future<List<Media>> _series;
  late Future<List<Media>> _anime;

  @override
  void initState() {
    super.initState();
    _film = _muat(widget.service.getMovies);
    _series = _muat(widget.service.getSeries);
    _anime = _muat(widget.service.getAnime);
  }

  // ignore(): error ditampilkan FutureBuilder, yang baru mendengarkan di frame
  // berikutnya. Tanpa ini error bisa dianggap tidak ditangani.
  Future<List<Media>> _muat(Future<List<Media>> Function() ambil) =>
      ambil()..ignore();

  // Pull-to-refresh: ketiga baris dimuat ulang.
  Future<void> _muatSemua() async {
    setState(() {
      _film = _muat(widget.service.getMovies);
      _series = _muat(widget.service.getSeries);
      _anime = _muat(widget.service.getAnime);
    });
    try {
      // Menunggu ketiganya selesai, baru indikator refresh hilang.
      await Future.wait([_film, _series, _anime]);
    } catch (_) {
      // Error sudah ditampilkan di barisnya masing-masing.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', width: 32),
            const SizedBox(width: 8),
            const Text('Tontonin'),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _muatSemua,
        // Column (bukan ListView): hanya 4 bagian, dan semua baris langsung
        // memuat datanya walau belum terlihat di layar.
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 8, bottom: 20),
          child: Column(
            children: [
              // Loading dan error film sudah ditampilkan oleh baris Film.
              FutureBuilder<List<Media>>(
                future: _film,
                builder: (context, snapshot) {
                  final items = snapshot.data;
                  if (items == null || items.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return _Banner(media: items.first);
                },
              ),
              _Baris(
                judul: 'Film Populer',
                future: _film,
                ambil: widget.service.getMovies,
                onCobaLagi: () => setState(() {
                  _film = _muat(widget.service.getMovies);
                }),
              ),
              _Baris(
                judul: 'Series Populer',
                future: _series,
                ambil: widget.service.getSeries,
                onCobaLagi: () => setState(() {
                  _series = _muat(widget.service.getSeries);
                }),
              ),
              _Baris(
                judul: 'Anime Populer',
                future: _anime,
                ambil: widget.service.getAnime,
                onCobaLagi: () => setState(() {
                  _anime = _muat(widget.service.getAnime);
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Film unggulan. Memakai backdrop, kalau tidak ada memakai poster.
class _Banner extends StatelessWidget {
  final Media media;

  const _Banner({required this.media});

  @override
  Widget build(BuildContext context) {
    // Awalan supaya tidak bentrok dengan film yang sama di baris Film.
    final tag = 'banner-${media.heroTag}';
    final url = media.backdropUrl ?? media.posterUrl;
    // surfaceContainerHighest = warna surface di DESIGN.md (colorScheme.surface
    // dipakai sebagai latar halaman).
    final blok = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => bukaDetail(context, media, tag),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: tag,
                  child: url == null
                      ? blok
                      : Image.network(
                          url,
                          fit: BoxFit.cover,
                          semanticLabel: media.title,
                          loadingBuilder: (context, child, progress) =>
                              progress == null
                              ? child
                              : const Center(
                                  child: CircularProgressIndicator(),
                                ),
                          errorBuilder: (context, error, stackTrace) => blok,
                        ),
                ),
                // Judul di bawah, dengan latar gelap supaya terbaca.
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                    child: Text(
                      media.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Satu bagian Beranda: judul, "Semua ›", dan poster yang digeser ke samping.
class _Baris extends StatelessWidget {
  final String judul;
  final Future<List<Media>> future;
  final Future<List<Media>> Function() ambil; // untuk halaman "Semua"
  final VoidCallback onCobaLagi;

  const _Baris({
    required this.judul,
    required this.future,
    required this.ambil,
    required this.onCobaLagi,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  judul,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => SemuaPage(judul: judul, ambil: ambil),
                  ),
                ),
                child: const Text('Semua ›'),
              ),
            ],
          ),
        ),
        FutureBuilder<List<Media>>(
          future: future,
          builder: (context, snapshot) {
            // Saat refresh data lama masih ada, jadi tidak diganti spinner.
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return _kotak(const CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _kotak(
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: onCobaLagi,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              );
            }

            final items = snapshot.data!;
            if (items.isEmpty) return _kotak(const Text('Belum ada data.'));

            return SizedBox(
              height: 168,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                // 20 di tepi: 20 - 12 di sini, ditambah 12 milik poster terakhir.
                padding: const EdgeInsets.only(left: 20, right: 8),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final media = items[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: SizedBox(
                      width: 112,
                      child: PosterHero(
                        media: media,
                        tag: 'baris-${media.heroTag}',
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  // Tempat untuk loading, error, dan kosong. Minimal setinggi poster, boleh
  // lebih tinggi kalau ukuran huruf di HP diperbesar.
  Widget _kotak(Widget isi) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 168),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Center(child: isi),
    ),
  );
}
