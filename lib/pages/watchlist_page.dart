import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/watchlist_provider.dart';
import '../widgets/poster.dart';
import 'detail_page.dart';

/// Daftar tontonan yang disimpan. Geser ke kiri untuk menghapus.
class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<WatchlistProvider>().items;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      body: items.isEmpty
          ? const Center(child: Text('Belum ada tontonan tersimpan.'))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final media = items[index];
                return Dismissible(
                  key: ValueKey(media.heroTag),
                  direction: DismissDirection.endToStart,
                  // Terlihat di belakang item saat digeser.
                  background: Container(
                    color: colors.errorContainer,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: Icon(Icons.delete, color: colors.onErrorContainer),
                  ),
                  onDismissed: (_) =>
                      context.read<WatchlistProvider>().remove(media),
                  child: InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) => DetailPage(media: media),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 100,
                            child: AspectRatio(
                              aspectRatio: 2 / 3,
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
            ),
    );
  }
}
