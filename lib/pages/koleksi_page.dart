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

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Koleksi'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Watchlist (${koleksi.items.length})'),
              Tab(text: 'Favorit (${koleksi.favorites.length})'),
            ],
          ),
        ),
        body: TabBarView(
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

    return ListView.builder(
      // 6 di sini + 6 di tiap baris: tepi atas 12, jarak antarposter 12.
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final media = items[index];
        return Dismissible(
          // Judul yang sama bisa ada di dua tab, jadi key diberi awalan tab.
          key: ValueKey('$tab-${media.heroTag}'),
          direction: DismissDirection.endToStart,
          // Terlihat di belakang item saat digeser.
          background: Container(
            color: warnaHapus,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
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
                      child: Poster(media: media),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      media.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
