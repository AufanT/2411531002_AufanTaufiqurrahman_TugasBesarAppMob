import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/media.dart';
import '../providers/settings_provider.dart';
import '../providers/watchlist_provider.dart';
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
    // watch: ikon tombol berganti saat tema berubah.
    final isDark = context.watch<SettingsProvider>().isDark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', width: 32),
            const SizedBox(width: 8),
            // scaleDown: tetap muat di samping tombol tema kalau huruf HP besar.
            const Flexible(
              child: FittedBox(fit: BoxFit.scaleDown, child: Text('Tontonin')),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Ganti ke mode terang' : 'Ganti ke mode gelap',
            // read: cukup memanggil aksi. Pilihan disimpan di
            // shared_preferences oleh SettingsProvider.
            onPressed: () => context.read<SettingsProvider>().setDark(!isDark),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                isDark ? Icons.dark_mode : Icons.light_mode,
                // Key berbeda menandai child baru, sehingga animasi berjalan.
                key: ValueKey(isDark),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _muatSemua,
        // Column (bukan ListView): hanya 4 bagian, dan semua baris langsung
        // memuat datanya walau belum terlihat di layar.
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 8, bottom: 32),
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
                  // Key baru setelah dimuat ulang: carousel mulai dari film 1.
                  return _Banner(
                    key: ObjectKey(items),
                    items: items.take(5).toList(),
                  );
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

/// Carousel film unggulan: gambar yang bisa digeser, titik penanda, lalu panel
/// judul dan tombol untuk film yang sedang tampil. Ganti sendiri tiap 5 detik.
class _Banner extends StatefulWidget {
  final List<Media> items; // tidak kosong

  const _Banner({super.key, required this.items});

  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> {
  final _controller = PageController();
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _mulaiTimer();
  }

  void _mulaiTimer() {
    final jumlah = widget.items.length;
    if (jumlah < 2) return;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      _controller.animateToPage(
        (_index + 1) % jumlah, // dari film terakhir kembali ke film 1
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // Gambar satu film: backdrop, kalau tidak ada memakai poster.
  Widget _gambar(Media media, Widget blok) {
    final url = media.backdropUrl ?? media.posterUrl;
    if (url == null) return blok;
    return Image.network(
      url,
      fit: BoxFit.cover,
      semanticLabel: media.title,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const Center(child: CircularProgressIndicator()),
      errorBuilder: (context, error, stackTrace) => blok,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final jumlah = widget.items.length;
    final media = widget.items[_index];
    final tahun = media.tahun;
    // watch: label tombol berubah saat watchlist berubah.
    final saved = context.watch<WatchlistProvider>().isSaved(media);
    // surfaceContainerHighest = warna surface di DESIGN.md (colorScheme.surface
    // dipakai sebagai latar halaman).
    final blok = ColoredBox(color: theme.colorScheme.surfaceContainerHighest);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Tanpa Hero: bentuk banner berbeda dengan poster di detail.
        onTap: () => bukaDetail(context, media),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          // Material (bukan ColoredBox): efek tekan tombol tetap terlihat.
          child: Material(
            color: theme.colorScheme.surfaceContainerHighest,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hanya gambar yang digeser, jadi tinggi panel tidak perlu
                // ditentukan dan tetap aman kalau huruf HP diperbesar.
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      // dragDetails hanya ada kalau digeser jari, bukan oleh
                      // animateToPage dari timer.
                      if (notification is ScrollStartNotification &&
                          notification.dragDetails != null) {
                        _timer?.cancel();
                      } else if (notification is ScrollEndNotification &&
                          !(_timer?.isActive ?? false)) {
                        _mulaiTimer();
                      }
                      return false;
                    },
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: jumlah,
                      onPageChanged: (index) => setState(() => _index = index),
                      itemBuilder: (context, index) =>
                          _gambar(widget.items[index], blok),
                    ),
                  ),
                ),
                if (jumlah > 1)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Semantics(
                      label: 'Film ${_index + 1} dari $jumlah',
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < jumlah; i++)
                            Container(
                              key: ValueKey('titik-$i'),
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i == _index
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.outlineVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Film unggulan',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        media.title,
                        // 1 baris: tinggi panel tetap saat film berganti.
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        tahun == null
                            ? media.teksRating
                            : '$tahun · ${media.teksRating}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: () => bukaDetail(context, media),
                              child: const Text('Lihat detail'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              // read: cukup memanggil aksi.
                              onPressed: () => context
                                  .read<WatchlistProvider>()
                                  .toggle(media),
                              child: Text(saved ? 'Tersimpan' : '+ Watchlist'),
                            ),
                          ),
                        ],
                      ),
                    ],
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
              height: 192, // poster 168 + jarak 4 + rating 20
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
                      child: Column(
                        children: [
                          SizedBox(
                            width: 112,
                            height: 168,
                            child: PosterHero(
                              media: media,
                              tag: 'baris-${media.heroTag}',
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Di luar Hero, jadi yang terbang hanya poster.
                          // scaleDown: tetap muat kalau huruf HP diperbesar.
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                media.teksRating,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ),
                        ],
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

  // Tempat untuk loading, error, dan kosong. Minimal setinggi baris poster, boleh
  // lebih tinggi kalau ukuran huruf di HP diperbesar.
  Widget _kotak(Widget isi) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 192),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Center(child: isi),
    ),
  );
}
