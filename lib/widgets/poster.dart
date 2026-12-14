import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/media.dart';
import '../pages/detail_page.dart';
import '../providers/watchlist_provider.dart';

/// Poster satu tontonan, dengan lencana bookmark kalau ada di watchlist.
/// Tekan lama membuka menu. Placeholder dipakai kalau poster tidak ada atau
/// gagal dimuat.
class Poster extends StatelessWidget {
  final Media media;

  /// false untuk poster besar di DetailPage, yang sudah punya tombol sendiri.
  final bool bisaTekanLama;

  /// false di Koleksi: di sana lencana bookmark tidak ditampilkan.
  final bool tampilkanLencana;

  const Poster({
    super.key,
    required this.media,
    this.bisaTekanLama = true,
    this.tampilkanLencana = true,
  });

  @override
  Widget build(BuildContext context) {
    // watch: lencana muncul atau hilang saat watchlist berubah.
    final saved = context.watch<WatchlistProvider>().isSaved(media);
    final warna = Theme.of(context).colorScheme;

    // Hanya long press yang ditangani di sini. Tap tetap milik pemanggil:
    // lepas cepat = tap, tahan = menu.
    return GestureDetector(
      // opaque: area kosong saat poster dimuat juga bisa ditekan.
      behavior: HitTestBehavior.opaque,
      onLongPress: bisaTekanLama ? () => _bukaMenu(context) : null,
      child: Stack(
        // expand: gambar tetap memenuhi ukuran yang diberikan pemanggil.
        fit: StackFit.expand,
        children: [
          _gambar(context),
          if (saved && tampilkanLencana)
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: warna.surface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.bookmark,
                  size: 16,
                  color: warna.primary,
                  semanticLabel: 'Ada di watchlist',
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _bukaMenu(BuildContext context) {
    // Diambil sekarang: di tab Watchlist, poster ini hilang dari daftar kalau
    // watchlist-nya dimatikan lewat menu, sehingga context-nya tidak bisa dipakai.
    final navigator = Navigator.of(context);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        // watch dengan context milik menu: statusnya langsung berubah.
        final koleksi = context.watch<WatchlistProvider>();
        final saved = koleksi.isSaved(media);
        final favorite = koleksi.isFavorite(media);
        final textTheme = Theme.of(context).textTheme;
        final gayaLabel = textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        );

        return SafeArea(
          // Bisa digulir supaya tidak overflow saat layar landscape.
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 48,
                          height: 72,
                          child: Poster(
                            media: media,
                            bisaTekanLama: false,
                            tampilkanLencana: false,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              media.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${media.teksMeta} · ${media.teksRating}',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                  title: const Text('Watchlist'),
                  trailing: saved ? Text('Tersimpan', style: gayaLabel) : null,
                  onTap: () => context.read<WatchlistProvider>().toggle(media),
                ),
                ListTile(
                  leading: Icon(
                    favorite ? Icons.favorite : Icons.favorite_border,
                  ),
                  title: const Text('Favorit'),
                  trailing: favorite ? Text('Disukai', style: gayaLabel) : null,
                  onTap: () =>
                      context.read<WatchlistProvider>().toggleFavorite(media),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Lihat detail'),
                  onTap: () {
                    navigator.pop(); // tutup menu dulu
                    navigator.push(
                      MaterialPageRoute<void>(
                        builder: (context) => DetailPage(media: media),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _gambar(BuildContext context) {
    final url = media.posterUrl;
    if (url == null) return _placeholder(context);

    return Image.network(
      url,
      fit: BoxFit.cover,
      semanticLabel: media.title,
      // progress bernilai null berarti gambar sudah selesai diunduh.
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const Center(child: CircularProgressIndicator()),
      errorBuilder: (context, error, stackTrace) => _placeholder(context),
    );
  }

  Widget _placeholder(BuildContext context) {
    // Material (bukan Container): saat animasi Hero, teks tetap punya gaya dan
    // tidak bergaris bawah kuning.
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // scaleDown: di header menu (lebar 48) ikonnya ikut mengecil.
              const FittedBox(
                fit: BoxFit.scaleDown,
                child: Icon(Icons.movie_outlined, size: 40),
              ),
              // Poster kecil (daftar Koleksi): judul tidak muat, ikon saja.
              if (constraints.maxHeight >= 120) ...[
                const SizedBox(height: 8),
                // Flexible: kalau huruf HP besar, judul dipotong, tidak overflow.
                Flexible(
                  child: Text(
                    media.title,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Membuka detail. [heroTag] diisi kalau asalnya poster: tag yang sama dipakai
/// Hero di poster asal dan di DetailPage.
void bukaDetail(BuildContext context, Media media, [String? heroTag]) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (context) => DetailPage(media: media, heroTag: heroTag),
    ),
  );
}

/// Poster yang bisa ditap ke detail dengan animasi Hero.
class PosterHero extends StatelessWidget {
  final Media media;
  final String tag;

  const PosterHero({super.key, required this.media, required this.tag});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // opaque: area kosong saat poster dimuat juga bisa ditap.
      behavior: HitTestBehavior.opaque,
      onTap: () => bukaDetail(context, media, tag),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12), // radius 12, sama dengan tombol
        child: Hero(
          tag: tag,
          child: Poster(media: media),
        ),
      ),
    );
  }
}
