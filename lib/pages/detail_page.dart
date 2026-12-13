import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/media.dart';
import '../providers/watchlist_provider.dart';
import '../widgets/poster.dart';

/// Detail satu tontonan. Data dikirim dari beranda lewat constructor.
class DetailPage extends StatelessWidget {
  final Media media;

  const DetailPage({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // watch: halaman dibangun ulang saat isi watchlist berubah.
    final saved = context.watch<WatchlistProvider>().isSaved(media);

    return Scaffold(
      appBar: AppBar(),
      // Bisa digulir supaya sinopsis panjang tidak overflow.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: SizedBox(
                width: 240,
                child: AspectRatio(
                  aspectRatio: 2 / 3,
                  child: Hero(
                    tag: media.heroTag,
                    child: Poster(media: media),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(media.title, style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.star, size: 20),
                const SizedBox(width: 4),
                // TMDB mengirim 0 kalau belum ada yang memberi nilai.
                Text(
                  media.voteAverage == 0
                      ? 'Belum ada rating'
                      : '${media.voteAverage.toStringAsFixed(1)} / 10',
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              media.releaseDate.isEmpty
                  ? 'Tanggal rilis tidak diketahui'
                  : 'Rilis: ${media.releaseDate}',
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              // read: cukup memanggil aksi, tidak perlu mendengarkan perubahan.
              onPressed: () => context.read<WatchlistProvider>().toggle(media),
              icon: Icon(saved ? Icons.bookmark_remove : Icons.bookmark_add),
              label: Text(
                saved ? 'Hapus dari watchlist' : 'Simpan ke watchlist',
              ),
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
    );
  }
}
