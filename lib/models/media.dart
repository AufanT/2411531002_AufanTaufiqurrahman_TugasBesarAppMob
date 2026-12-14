const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// "15 Des 2026", atau '–' kalau tanggalnya tidak ada.
String teksTanggal(DateTime? tanggal) => tanggal == null
    ? '–'
    : '${tanggal.day} ${_bulan[tanggal.month - 1]} ${tanggal.year}';

/// Satu tontonan dari TMDB: film, series, atau anime.
class Media {
  final int id;
  final String type; // 'movie' atau 'tv'
  final String title;
  final String? posterPath;
  final String? backdropPath;
  final String overview;
  final double voteAverage;
  final String releaseDate; // bisa kosong kalau TMDB tidak tahu tanggalnya

  const Media({
    required this.id,
    required this.type,
    required this.title,
    required this.posterPath,
    this.backdropPath,
    required this.overview,
    required this.voteAverage,
    required this.releaseDate,
  });

  // Film memakai title/release_date, TV memakai name/first_air_date.
  factory Media.fromJson(Map<String, dynamic> json, String type) {
    return Media(
      id: json['id'] as int,
      type: type,
      title: (json['title'] ?? json['name'] ?? '') as String,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      overview: (json['overview'] ?? '') as String,
      // TMDB kadang mengirim int (misalnya 0), jadi dibaca sebagai num.
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
      releaseDate:
          (json['release_date'] ?? json['first_air_date'] ?? '') as String,
    );
  }

  // Kunci sama dengan JSON TMDB, jadi baris database dibaca lagi dengan fromJson.
  // Item yang disimpan sebelum database versi 3 backdropPath-nya null.
  Map<String, Object?> toMap() => {
    'type': type,
    'id': id,
    'title': title,
    'poster_path': posterPath,
    'backdrop_path': backdropPath,
    'overview': overview,
    'vote_average': voteAverage,
    'release_date': releaseDate,
  };

  // Tag Hero: id film dan TV bisa sama, jadi digabung dengan type.
  String get heroTag => '$type-$id';

  // Dipakai banner Beranda dan detail. null kalau tanggal rilis tidak diketahui.
  String? get tahun =>
      releaseDate.length >= 4 ? releaseDate.substring(0, 4) : null;

  // TMDB mengirim 0 kalau belum ada yang menilai.
  String get teksRating =>
      '★ ${voteAverage == 0 ? '–' : voteAverage.toStringAsFixed(1)}';

  // Anime juga 'tv': model tidak menyimpan genre.
  String get labelTipe => type == 'movie' ? 'Film' : 'TV';

  // "Film · 2026", atau tipenya saja kalau tahunnya tidak ada.
  String get teksMeta => tahun == null ? labelTipe : '$labelTipe · $tahun';

  // tryParse mengembalikan null kalau kosong atau tidak bisa dibaca.
  String get tanggalRilis => teksTanggal(DateTime.tryParse(releaseDate));

  String? get posterUrl =>
      posterPath == null ? null : 'https://image.tmdb.org/t/p/w500$posterPath';

  String? get backdropUrl => backdropPath == null
      ? null
      : 'https://image.tmdb.org/t/p/w780$backdropPath';
}
