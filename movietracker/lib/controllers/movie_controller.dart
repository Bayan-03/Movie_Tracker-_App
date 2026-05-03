import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../database/movie_database.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';

enum ViewState { loading, success, empty, error }

class MovieController extends GetxController {
  MovieController({TmdbService? service, MovieDatabase? database})
    : _service = service ?? TmdbService(),
      _database = database ?? MovieDatabase.instance;

  final TmdbService _service;
  final MovieDatabase _database;

  final RxList<Movie> movies = <Movie>[].obs;
  final RxList<Movie> favorites = <Movie>[].obs;
  final RxSet<int> favoriteIds = <int>{}.obs;
  final Rx<ViewState> state = ViewState.loading.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;

  final TextEditingController searchTextController = TextEditingController();

  bool get isSearching => searchQuery.value.trim().isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }

  Future<void> loadInitialData() async {
    await Future.wait([loadFavorites(), fetchPopularMovies()]);
  }

  Future<void> fetchPopularMovies() async {
    searchQuery.value = '';
    searchTextController.clear();
    await _loadMovies(() => _service.fetchPopularMovies(), allowCache: true);
  }

  Future<void> searchMovies(String query) async {
    final trimmedQuery = query.trim();
    searchQuery.value = trimmedQuery;

    if (trimmedQuery.isEmpty) {
      await fetchPopularMovies();
      return;
    }

    await _loadMovies(() => _service.searchMovies(trimmedQuery));
  }

  Future<void> _loadMovies(
    Future<List<Movie>> Function() request, {
    bool allowCache = false,
  }) async {
    state.value = ViewState.loading;
    errorMessage.value = '';

    try {
      final results = await request();
      movies.assignAll(results);

      if (allowCache && results.isNotEmpty) {
        await _database.cacheMovies(results);
      }

      state.value = results.isEmpty ? ViewState.empty : ViewState.success;
    } catch (error) {
      if (allowCache) {
        final cachedMovies = await _database.getCachedMovies();
        movies.assignAll(cachedMovies);

        if (cachedMovies.isNotEmpty) {
          errorMessage.value = error.toString();
          state.value = ViewState.success;
          return;
        }
      }

      movies.clear();
      errorMessage.value = error.toString();
      state.value = ViewState.error;
    }
  }

  Future<void> loadFavorites() async {
    final savedFavorites = await _database.getFavoriteMovies();
    favorites.assignAll(savedFavorites);
    favoriteIds.assignAll(savedFavorites.map((movie) => movie.id));
  }

  Future<void> toggleFavorite(Movie movie) async {
    if (favoriteIds.contains(movie.id)) {
      await _database.removeFavorite(movie.id);
      favoriteIds.remove(movie.id);
      favorites.removeWhere((item) => item.id == movie.id);
      Get.snackbar('Removed', '${movie.title} removed from favorites.');
      return;
    }

    await _database.addFavorite(movie);
    favoriteIds.add(movie.id);
    favorites.insert(0, movie);
    Get.snackbar('Saved', '${movie.title} added to favorites.');
  }

  bool isFavorite(Movie movie) => favoriteIds.contains(movie.id);
}
