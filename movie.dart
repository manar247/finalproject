class Movie {
  final int id;
  final String title;
  final String posterPath;
  final double rating;
  final String note;

  Movie({
    required this.id,
    required this.title,
    required this.posterPath,
    required this.rating,
    this.note = '',
  });

  factory Movie.fromJson(Map<String, dynamic> json) => Movie(
    id: (json['id'] as num?)?.toInt() ?? 0,
    title: (json['title'] as String?) ?? 'Untitled',
    posterPath: (json['poster_path'] as String?) ?? '',
    rating: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'poster_path': posterPath,
    'rating': rating,
    'note': note,
  };

  factory Movie.fromMap(Map<String, dynamic> map) => Movie(
    id: (map['id'] as num?)?.toInt() ?? 0,
    title: (map['title'] as String?) ?? 'Untitled',
    posterPath: (map['poster_path'] as String?) ?? '',
    rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
    note: (map['note'] as String?) ?? '',
  );
}