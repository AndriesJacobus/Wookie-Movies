class Movie {
  final String id;
  final String title;
  final String backdrop;
  final List<String> cast;
  final String classification;
  final List<String> director;
  final List<String> genres;
  final double imdbRating;
  final String length;
  final String overview;
  final String poster;
  final DateTime releasedOn;
  final String slug;

  Movie({
    required this.id,
    required this.title,
    required this.backdrop,
    required this.cast,
    required this.classification,
    required this.director,
    required this.genres,
    required this.imdbRating,
    required this.length,
    required this.overview,
    required this.poster,
    required this.releasedOn,
    required this.slug,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    // Handle director field that can be either String or List<String>
    List<String> processDirector(dynamic directorField) {
      if (directorField is String) {
        return [directorField];
      } else if (directorField is List) {
        return directorField.map((x) => x.toString()).toList();
      }
      return [];
    }

    return Movie(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      backdrop: json['backdrop'] ?? '',
      cast: List<String>.from(json['cast']?.map((x) => x.toString()) ?? []),
      classification: json['classification'] ?? '',
      director: processDirector(json['director']),
      genres: List<String>.from(json['genres']?.map((x) => x.toString()) ?? []),
      imdbRating: (json['imdb_rating'] ?? 0.0).toDouble(),
      length: json['length'] ?? '',
      overview: json['overview'] ?? '',
      poster: json['poster'] ?? '',
      releasedOn: json['released_on'] != null
          ? DateTime.parse(json['released_on'])
          : DateTime.now(),
      slug: json['slug'] ?? '',
    );
  }
}
