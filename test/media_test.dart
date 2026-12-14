import 'package:flutter_test/flutter_test.dart';
import 'package:tontonin_2011/models/media.dart';

void main() {
  test('toMap lalu fromJson sama, kecuali backdropPath tidak disimpan', () {
    const media = Media(
      id: 7,
      type: 'tv',
      title: 'Judul',
      posterPath: '/p.jpg',
      backdropPath: '/b.jpg',
      overview: 'Sinopsis',
      voteAverage: 8.5,
      releaseDate: '2020-01-01',
    );
    final hasil = Media.fromJson(media.toMap(), 'tv');
    expect(hasil.toMap(), media.toMap());
    expect(media.toMap().containsKey('backdrop_path'), isFalse);
    expect(hasil.backdropPath, isNull);
  });

  test('tahun dan teksRating, termasuk saat datanya kosong', () {
    Media buat(String releaseDate, double voteAverage) => Media(
      id: 1,
      type: 'movie',
      title: 'Judul',
      posterPath: null,
      overview: '',
      voteAverage: voteAverage,
      releaseDate: releaseDate,
    );

    expect(buat('2024-01-02', 7.46).tahun, '2024');
    expect(buat('2024-01-02', 7.46).teksRating, '★ 7.5');
    expect(buat('', 0).tahun, isNull);
    expect(buat('', 0).teksRating, '★ –');
  });

  test('tanggalRilis memakai nama bulan Indonesia, dan labelTipe', () {
    Media buat(String type, String releaseDate) => Media(
      id: 1,
      type: type,
      title: 'Judul',
      posterPath: null,
      overview: '',
      voteAverage: 0,
      releaseDate: releaseDate,
    );

    expect(buat('movie', '2026-12-15').tanggalRilis, '15 Des 2026');
    expect(buat('movie', '2024-05-01').tanggalRilis, '1 Mei 2024');
    expect(buat('movie', '').tanggalRilis, '–');
    expect(buat('movie', '').labelTipe, 'Film');
    expect(buat('tv', '').labelTipe, 'TV');
  });

  test('teksMeta: tipe dan tahun, atau tipe saja', () {
    Media buat(String type, String releaseDate) => Media(
      id: 1,
      type: type,
      title: 'Judul',
      posterPath: null,
      overview: '',
      voteAverage: 0,
      releaseDate: releaseDate,
    );

    expect(buat('movie', '2024-01-02').teksMeta, 'Film · 2024');
    expect(buat('tv', '2024-01-02').teksMeta, 'TV · 2024');
    expect(buat('movie', '').teksMeta, 'Film');
    expect(buat('tv', '').teksMeta, 'TV');
  });

  test('fromJson membaca bentuk film', () {
    final media = Media.fromJson({
      'id': 1,
      'title': 'Film A',
      'release_date': '2024-01-02',
      'poster_path': '/a.jpg',
      'backdrop_path': '/latar.jpg',
      'overview': 'Sinopsis',
      'vote_average': 7.5,
    }, 'movie');

    expect(media.id, 1);
    expect(media.type, 'movie');
    expect(media.title, 'Film A');
    expect(media.releaseDate, '2024-01-02');
    expect(media.overview, 'Sinopsis');
    expect(media.voteAverage, 7.5);
    expect(media.posterUrl, 'https://image.tmdb.org/t/p/w500/a.jpg');
    expect(media.backdropUrl, 'https://image.tmdb.org/t/p/w780/latar.jpg');
  });

  test('fromJson membaca bentuk TV, poster null, rating int', () {
    final media = Media.fromJson({
      'id': 2,
      'name': 'Series B',
      'first_air_date': '2023-05-06',
      'poster_path': null,
      'backdrop_path': null,
      'vote_average': 8,
    }, 'tv');

    expect(media.type, 'tv');
    expect(media.title, 'Series B');
    expect(media.releaseDate, '2023-05-06');
    expect(media.overview, '');
    expect(media.voteAverage, 8.0);
    expect(media.posterUrl, isNull);
    expect(media.backdropUrl, isNull);
  });
}
