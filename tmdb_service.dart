import 'dart:convert';
import 'package:http/http.dart' as http;
import 'movie.dart';

class TmdbService {
  static const String apiKey = String.fromEnvironment(
    'TMDB_API_KEY',
    defaultValue: '9038d4632d17246e526461f0b06c1ebb',
  );

  Future<List<Movie>> fetchMovies({String query = ''}) async {
    if (apiKey.isEmpty) {
      throw Exception('Missing TMDB_API_KEY define');
    }

    final trimmedQuery = query.trim();
    final uri = trimmedQuery.isEmpty
        ? Uri.https('api.themoviedb.org', '/3/movie/popular', {
      'api_key': apiKey,
    })
        : Uri.https('api.themoviedb.org', '/3/search/movie', {
      'api_key': apiKey,
      'query': trimmedQuery,
    });

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final rawList = (decoded['results'] as List?) ?? [];

    final movies = <Movie>[];
    for (final item in rawList) {
      if (item is Map<String, dynamic>) {
        movies.add(Movie.fromJson(item));
      }
    }
    return movies;
  }
}