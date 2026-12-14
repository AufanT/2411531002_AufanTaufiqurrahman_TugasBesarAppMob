import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/media.dart';
import '../providers/watchlist_provider.dart';
import '../widgets/poster.dart';

/// Detail satu tontonan. Data dikirim lewat constructor.
class DetailPage extends StatelessWidget {
  final Media media;

  /// Tag Hero milik poster yang ditap di baris Beranda atau halaman Semua.
  /// Dari banner, Koleksi, dan menu tekan lama tidak diisi, jadi tidak ada
  /// animasi Hero.
  final String? heroTag;

  const DetailPage({super.key, required this.media, this.heroTag});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // watch: halaman dibangun ulang saat watchlist atau favorit berubah.
    final koleksi = context.watch<WatchlistProvider>();
    final saved = koleksi.isSaved(media);
    final favorite = koleksi.isFavorite(media);
    final tanggal = media.releaseDate;

    return Scaffold(
      // SafeArea: tanpa AppBar, gambar tidak boleh tertimpa status bar.
      body: SafeArea(
        child: Stack(
          children: [
            // Bisa digulir supaya sinopsis panjang tidak overflow.
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _kepala(context),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(media.title, style: textTheme.headlineSmall),
                        if (tanggal.length >= 4)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Chip(label: Text(tanggal.substring(0, 4))),
                          ),
                        const SizedBox(height: 12),
                        // IntrinsicHeight: ketiga kotak sama tinggi.
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // TMDB mengirim 0 kalau belum ada yang menilai.
                              _kotak(
                                context,
                                'Rating',
                                media.voteAverage == 0
                                    ? '–'
                                    : media.voteAverage.toStringAsFixed(1),
                              ),
                              const SizedBox(width: 12),
                              _kotak(
                                context,
                                'Rilis',
                                tanggal.isEmpty ? '–' : tanggal,
                              ),
                              const SizedBox(width: 12),
                              // Anime juga 'tv': model tidak menyimpan genre.
                              _kotak(
                                context,
                                'Tipe',
                                media.type == 'movie' ? 'Film' : 'TV',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                // read: cukup memanggil aksi, tidak perlu
                                // mendengarkan.
                                onPressed: () => context
                                    .read<WatchlistProvider>()
                                    .toggle(media),
                                icon: Icon(
                                  saved
                                      ? Icons.bookmark
                                      : Icons.bookmark_border,
                                ),
                                label: Text(saved ? 'Tersimpan' : 'Watchlist'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => context
                                    .read<WatchlistProvider>()
                                    .toggleFavorite(media),
                                icon: Icon(
                                  favorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                ),
                                label: Text(favorite ? 'Disukai' : 'Favorit'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          media.overview.isEmpty
                              ? 'Sinopsis belum tersedia.'
                              : media.overview,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Di luar area gulir, jadi tombol kembali selalu terlihat.
            Positioned(
              top: 8,
              left: 8,
              child: BackButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Backdrop setinggi 250, dengan poster menumpuk di tepi bawahnya. Tinggi 340
  // = 250 + separuh poster, supaya poster tetap di dalam Stack dan bisa disentuh.
  Widget _kepala(BuildContext context) {
    final url = media.backdropUrl;
    // surfaceContainerHighest = warna surface di DESIGN.md.
    final blok = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
    );

    return SizedBox(
      height: 340,
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: 250,
            child: url == null
                ? blok
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                        ? child
                        : const Center(child: CircularProgressIndicator()),
                    errorBuilder: (context, error, stackTrace) => blok,
                  ),
          ),
          Positioned(
            left: 20,
            bottom: 0,
            width: 120,
            height: 180,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Hero(
                tag: heroTag ?? media.heroTag,
                child: Poster(media: media, bisaTekanLama: false),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Satu kotak info: label kecil di atas, nilainya di bawah.
  Widget _kotak(BuildContext context, String label, String nilai) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(label, style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            // scaleDown: tanggal tetap satu baris di HP kecil.
            FittedBox(fit: BoxFit.scaleDown, child: Text(nilai)),
          ],
        ),
      ),
    );
  }
}
