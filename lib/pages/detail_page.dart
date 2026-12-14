import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/media.dart';
import '../providers/watchlist_provider.dart';
import '../widgets/poster.dart';

/// Detail satu tontonan. Data dikirim dari beranda lewat constructor.
class DetailPage extends StatelessWidget {
  final Media media;

  /// Tag Hero milik poster yang ditap di Beranda. Dari Koleksi dan menu tekan
  /// lama tidak diisi, jadi tidak ada animasi Hero.
  final String? heroTag;

  const DetailPage({super.key, required this.media, this.heroTag});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // watch: halaman dibangun ulang saat watchlist atau favorit berubah.
    final koleksi = context.watch<WatchlistProvider>();
    final saved = koleksi.isSaved(media);
    final favorite = koleksi.isFavorite(media);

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
                    tag: heroTag ?? media.heroTag,
                    child: Poster(media: media, bisaTekanLama: false),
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
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    // read: cukup memanggil aksi, tidak perlu mendengarkan.
                    onPressed: () =>
                        context.read<WatchlistProvider>().toggle(media),
                    icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                    label: Text(saved ? 'Tersimpan' : 'Watchlist'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        context.read<WatchlistProvider>().toggleFavorite(media),
                    icon: Icon(
                      favorite ? Icons.favorite : Icons.favorite_border,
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
    );
  }
}
