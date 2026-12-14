import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/media.dart';
import '../providers/watchlist_provider.dart';
import '../theme.dart';
import '../widgets/poster.dart';
import 'detail_page.dart';

/// Koleksi: tab Watchlist dan Favorit. Geser ke kiri untuk menghapus.
class KoleksiPage extends StatelessWidget {
  const KoleksiPage({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: jumlah di tab dan isi daftar ikut berubah.
    final koleksi = context.watch<WatchlistProvider>();
    final warna = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: const Text('Koleksi')),
        body: Column(
          children: [
            // Tampilan segmented: TabBar di dalam kotak berwarna surface.
            Container(
              margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: warna.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                // Latar tab aktif selebar tab, bukan garis bawah selebar teks.
                indicator: BoxDecoration(
                  color: warna.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                splashBorderRadius: BorderRadius.circular(8),
                dividerColor: Colors.transparent,
                labelColor: warna.onSecondaryContainer,
                tabs: [
                  Tab(text: 'Watchlist (${koleksi.items.length})'),
                  Tab(text: 'Favorit (${koleksi.favorites.length})'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _Daftar(
                    tab: 'watchlist',
                    items: koleksi.items,
                    pesanKosong: 'Belum ada tontonan di watchlist.',
                    onHapus: koleksi.remove,
                  ),
                  _Daftar(
                    tab: 'favorit',
                    items: koleksi.favorites,
                    pesanKosong: 'Belum ada favorit.',
                    onHapus: koleksi.removeFavorite,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Isi satu tab.
class _Daftar extends StatelessWidget {
  final String tab; // awalan key Dismissible
  final List<Media> items;
  final String pesanKosong;
  final void Function(Media media) onHapus;

  const _Daftar({
    required this.tab,
    required this.items,
    required this.pesanKosong,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return Center(child: Text(pesanKosong));

    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Text(
            'Geser ke kiri untuk menghapus · tap untuk detail',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            // 6 di sini + 6 di tiap baris: tepi atas 12, jarak antarposter 12.
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: items.length,
            itemBuilder: (context, index) => _baris(context, items[index]),
          ),
        ),
      ],
    );
  }

  Widget _baris(BuildContext context, Media media) {
    final textTheme = Theme.of(context).textTheme;

    return Dismissible(
      // Judul yang sama bisa ada di dua tab, jadi key diberi awalan tab.
      key: ValueKey('$tab-${media.heroTag}'),
      direction: DismissDirection.endToStart,
      // Terlihat di belakang item saat digeser.
      background: Container(
        color: warnaHapus,
        padding: const EdgeInsets.only(right: 20),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(Icons.delete, color: Colors.white),
            SizedBox(width: 8),
            Text('Hapus', style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
      onDismissed: (_) => onHapus(media),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (context) => DetailPage(media: media),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 96,
                  child: Poster(media: media, tampilkanLencana: false),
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
                    Text(media.teksMeta, style: textTheme.bodySmall),
                    Text(media.teksRating, style: textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
