import 'package:flutter/material.dart';

import '../models/media.dart';

/// Poster satu tontonan. Placeholder dipakai kalau poster tidak ada atau gagal
/// dimuat.
class Poster extends StatelessWidget {
  final Media media;

  const Poster({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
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
              const Icon(Icons.movie_outlined, size: 40),
              // Poster kecil (daftar Koleksi): judul tidak muat, ikon saja.
              if (constraints.maxHeight >= 120) ...[
                const SizedBox(height: 8),
                Text(
                  media.title,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
