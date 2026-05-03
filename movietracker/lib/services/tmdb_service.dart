import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/movie.dart';

class TmdbService {
  TmdbService({http.Client? client}) : _client = client ?? http.Client();

  static const String _apiKey = 'ed8bb09cc47833e977f839f129518b40';
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  final http.Client _client;

  Future<List<Movie>> fetchPopularMovies() {
    return _fetchMovies(Uri.parse('$_baseUrl/movie/popular?api_key=$_apiKey'));
  }

  Future<List<Movie>> searchMovies(String query) {
    final uri = Uri.parse(
      '$_baseUrl/search/movie',
    ).replace(queryParameters: {'api_key': _apiKey, 'query': query});
    return _fetchMovies(uri);
  }

  Future<List<Movie>> _fetchMovies(Uri uri) async {
    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 12));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw TmdbException('TMDB request failed (${response.statusCode}).');
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final results = decoded['results'] as List<dynamic>? ?? <dynamic>[];

      return results
          .whereType<Map<String, dynamic>>()
          .map(Movie.fromJson)
          .where((movie) => movie.id != 0)
          .toList();
    } on SocketException {
      throw const TmdbException('No internet connection. Showing saved data.');
    } on HttpException {
      throw const TmdbException('Could not reach TMDB. Try again later.');
    } on FormatException {
      throw const TmdbException('Invalid server response.');
    }
  }
}

class TmdbException implements Exception {
  const TmdbException(this.message);

  final String message;

  @override
  String toString() => message;
}
