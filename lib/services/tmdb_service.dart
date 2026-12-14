import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/media.dart';

/// Error dengan pesan yang boleh langsung ditampilkan ke pengguna.
class TmdbException implements Exception {
  final String message;

  const TmdbException(this.message);

  @override
  String toString() => message;
}

class TmdbService {
  final http.Client _client;
  final String apiKey;

  TmdbService({
    http.Client? client,
    this.apiKey = const String.fromEnvironment('TMDB_API_KEY'),
  }) : _client = client ?? http.Client();

  Future<List<Media>> getMovies() => _get('/3/movie/popular', 'movie', {});

  // Genre 16 = Animation: series tanpa animasi, anime = animasi berbahasa Jepang.
  Future<List<Media>> getSeries() =>
      _get('/3/discover/tv', 'tv', {'without_genres': '16'});

  Future<List<Media>> getAnime() => _get('/3/discover/tv', 'tv', {
    'with_genres': '16',
    'with_original_language': 'ja',
  });

  // /search/multi mencampur film, TV, dan orang, jadi type tidak bisa
  // ditentukan dari awal (null).
  Future<List<Media>> search(String kataKunci) => _get(
    '/3/search/multi',
    null,
    {'query': kataKunci, 'include_adult': 'false'},
  );

  Future<List<Media>> _get(
    String path,
    String? type,
    Map<String, String> params,
  ) async {
    // Pesan error sengaja tidak memuat uri, karena uri berisi API key.
    final uri = Uri.https('api.themoviedb.org', path, {
      'api_key': apiKey,
      ...params,
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 401) {
        throw const TmdbException('API key TMDB tidak valid atau belum diisi.');
      }
      if (response.statusCode != 200) {
        throw TmdbException(
          'Server TMDB bermasalah (kode ${response.statusCode}).',
        );
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final results = body['results'] as List<dynamic>;
      return results
          .cast<Map<String, dynamic>>()
          // type null (pencarian): selain movie dan tv dibuang.
          .where(
            (item) =>
                type != null ||
                item['media_type'] == 'movie' ||
                item['media_type'] == 'tv',
          )
          .map(
            (item) =>
                Media.fromJson(item, type ?? item['media_type'] as String),
          )
          .toList();
    } on TmdbException {
      rethrow;
    } on TimeoutException {
      throw const TmdbException('Koneksi terlalu lama. Coba lagi.');
    } on http.ClientException {
      throw const TmdbException(
        'Tidak bisa terhubung. Periksa koneksi internet.',
      );
    } catch (_) {
      throw const TmdbException('Data dari TMDB tidak bisa dibaca.');
    }
  }
}
