import 'package:flutter/material.dart';

import '../models/media.dart';
import '../widgets/poster.dart';

/// Detail satu tontonan. Data dikirim dari beranda lewat constructor.
class DetailPage extends StatelessWidget {
  final Media media;

  const DetailPage({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
