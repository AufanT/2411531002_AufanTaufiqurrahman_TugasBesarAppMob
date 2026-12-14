import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tontonin_2011/services/tmdb_service.dart';

// MockClient menggantikan jaringan asli dengan jawaban buatan.
TmdbService serviceDengan(
  String body, {
  int status = 200,
  List<Uri>? requests,
}) {
  return TmdbService(
    apiKey: 'key-palsu',
    client: MockClient((request) async {
      requests?.add(request.url);
      return http.Response(body, status);
    }),
  );
}

Matcher melemparPesan(String potongan) => throwsA(
  isA<TmdbException>().having((e) => e.message, 'message', contains(potongan)),
);

void main() {
  const hasil = '{"results":[{"id":1,"title":"A"}]}';

  test('status 200 menghasilkan daftar dengan type yang benar', () async {
    final service = serviceDengan(hasil);

    expect((await service.getMovies()).single.type, 'movie');
    expect((await service.getSeries()).single.type, 'tv');
    expect((await service.getAnime()).single.type, 'tv');
  });

  test('tiap kategori memanggil endpoint dan parameter yang benar', () async {
    final requests = <Uri>[];
    final service = serviceDengan(hasil, requests: requests);

    await service.getMovies();
    await service.getSeries();
    await service.getAnime();

    expect(requests[0].path, '/3/movie/popular');
    expect(requests[0].queryParameters, {'api_key': 'key-palsu'});
    expect(requests[1].path, '/3/discover/tv');
    expect(requests[1].queryParameters['without_genres'], '16');
    expect(requests[2].path, '/3/discover/tv');
    expect(requests[2].queryParameters['with_genres'], '16');
    expect(requests[2].queryParameters['with_original_language'], 'ja');
  });

  test('search hanya mengambil movie dan tv, type dari media_type', () async {
    final service = serviceDengan(
      '{"results":[{"id":1,"media_type":"movie","title":"A"},'
      '{"id":2,"media_type":"person","name":"B"},'
      '{"id":3,"media_type":"tv","name":"C"}]}',
    );

    final ditemukan = await service.search('a');

    expect(ditemukan.map((m) => '${m.type} ${m.title}'), ['movie A', 'tv C']);
  });

  test(
    'search memanggil /search/multi dengan query tanpa konten dewasa',
    () async {
      final requests = <Uri>[];

      await serviceDengan(hasil, requests: requests).search('one piece');

      expect(requests.single.path, '/3/search/multi');
      expect(requests.single.queryParameters, {
        'api_key': 'key-palsu',
        'query': 'one piece',
        'include_adult': 'false',
      });
    },
  );

  test('status 401 melempar pesan API key', () {
    expect(
      serviceDengan('', status: 401).getMovies(),
      melemparPesan('API key'),
    );
  });

  test('status 500 melempar pesan berisi kode', () {
    expect(serviceDengan('', status: 500).getMovies(), melemparPesan('500'));
  });

  test('tanpa internet melempar pesan koneksi', () {
    final service = TmdbService(
      apiKey: 'key-palsu',
      client: MockClient((_) async => throw http.ClientException('offline')),
    );

    expect(service.getMovies(), melemparPesan('koneksi internet'));
  });

  test('body bukan JSON melempar pesan tanpa URL dan key', () {
    expect(
      serviceDengan('<html>error</html>').getMovies(),
      throwsA(
        isA<TmdbException>().having(
          (e) => e.toString(),
          'toString',
          allOf(
            contains('tidak bisa dibaca'),
            isNot(contains('themoviedb')),
            isNot(contains('key-palsu')),
          ),
        ),
      ),
    );
  });
}
