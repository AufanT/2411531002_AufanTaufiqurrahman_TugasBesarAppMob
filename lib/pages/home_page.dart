import 'package:flutter/material.dart';

import '../models/media.dart';
import '../services/auth_service.dart';
import '../services/tmdb_service.dart';
import '../widgets/poster.dart';
import 'detail_page.dart';
import 'settings_page.dart';
import 'watchlist_page.dart';

/// Beranda: grid poster dengan tab Film, Series, dan Anime.
class HomePage extends StatelessWidget {
  final TmdbService service;
  final AuthService auth;

  const HomePage({super.key, required this.service, required this.auth});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Image.asset('assets/images/logo.png', width: 32),
              const SizedBox(width: 8),
              const Text('Tontonin'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.bookmarks_outlined),
              tooltip: 'Watchlist',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => const WatchlistPage(),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: 'Pengaturan',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => SettingsPage(auth: auth),
                ),
              ),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Film'),
              Tab(text: 'Series'),
              Tab(text: 'Anime'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _MediaGrid(load: service.getMovies),
            _MediaGrid(load: service.getSeries),
            _MediaGrid(load: service.getAnime),
          ],
        ),
      ),
    );
  }
}

/// Isi satu tab. [load] adalah fungsi pengambil data dari TmdbService.
class _MediaGrid extends StatefulWidget {
  final Future<List<Media>> Function() load;

  const _MediaGrid({required this.load});

  @override
  State<_MediaGrid> createState() => _MediaGridState();
}

class _MediaGridState extends State<_MediaGrid> {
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
                    return GestureDetector(
                      // opaque: area kosong saat poster dimuat juga bisa ditap.
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => DetailPage(media: media),
                        ),
                      ),
                      child: Hero(
                        tag: media.heroTag,
                        child: Poster(media: media),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
