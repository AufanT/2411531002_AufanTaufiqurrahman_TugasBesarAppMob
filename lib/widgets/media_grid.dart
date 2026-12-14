import 'package:flutter/material.dart';

import '../models/media.dart';
import 'poster.dart';

/// Grid satu kategori. [load] adalah fungsi pengambil data dari TmdbService.
class MediaGrid extends StatefulWidget {
  final Future<List<Media>> Function() load;

  const MediaGrid({super.key, required this.load});

  @override
  State<MediaGrid> createState() => _MediaGridState();
}

class _MediaGridState extends State<MediaGrid> {
  late Future<List<Media>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  // Dipakai tombol "Coba lagi" dan pull-to-refresh.
  Future<void> _reload() async {
    setState(() {
      _future = widget.load();
    });
    try {
      await _future;
    } catch (_) {
      // Error sudah ditampilkan oleh FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Media>>(
      future: _future,
      builder: (context, snapshot) {
        // Saat refresh data lama masih ada, jadi grid tidak diganti spinner.
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _reload,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final items = snapshot.data!;
        return RefreshIndicator(
          onRefresh: _reload,
          // AlwaysScrollableScrollPhysics: bisa ditarik walau isinya sedikit.
          child: items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: const [
                    Text('Belum ada data.', textAlign: TextAlign.center),
                  ],
                )
              : GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 150,
                    childAspectRatio: 2 / 3, // rasio poster TMDB
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final media = items[index];
                    return PosterHero(
                      media: media,
                      tag: 'semua-${media.heroTag}',
                    );
                  },
                ),
        );
      },
    );
  }
}
