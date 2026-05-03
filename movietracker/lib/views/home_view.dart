import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/movie_controller.dart';
import '../models/movie.dart';
import 'details_view.dart';
import 'widgets/empty_state.dart';
import 'widgets/movie_tile.dart';

class HomeView extends StatelessWidget {
  const HomeView({this.controller, super.key});

  final MovieController? controller;

  @override
  Widget build(BuildContext context) {
    final movieController = Get.put(controller ?? MovieController());

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Movie Tracker'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.movie_filter_outlined), text: 'Movies'),
              Tab(icon: Icon(Icons.favorite_border), text: 'Favorites'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _MoviesTab(controller: movieController),
            _FavoritesTab(controller: movieController),
          ],
        ),
      ),
    );
  }
}

class _MoviesTab extends StatelessWidget {
  const _MoviesTab({required this.controller});

  final MovieController controller;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: controller.fetchPopularMovies,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: controller.searchTextController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search movies',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: Obx(
                    () => controller.isSearching
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: controller.fetchPopularMovies,
                            icon: const Icon(Icons.close),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
                onSubmitted: controller.searchMovies,
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: true,
            child: Obx(() {
              if (controller.state.value == ViewState.loading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.state.value == ViewState.error) {
                return EmptyState(
                  icon: Icons.wifi_off,
                  title: 'Nothing to show',
                  message: controller.errorMessage.value,
                  actionLabel: 'Try again',
                  onActionPressed: controller.isSearching
                      ? () => controller.searchMovies(
                          controller.searchTextController.text,
                        )
                      : controller.fetchPopularMovies,
                );
              }

              if (controller.state.value == ViewState.empty) {
                return EmptyState(
                  icon: Icons.movie_outlined,
                  title: 'No movies found',
                  message: controller.isSearching
                      ? 'Try another search term.'
                      : 'Popular movies are unavailable right now.',
                );
              }

              return MovieGrid(
                movies: controller.movies,
                controller: controller,
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  const _FavoritesTab({required this.controller});

  final MovieController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.favorites.isEmpty) {
        return const EmptyState(
          icon: Icons.favorite_border,
          title: 'No favorites yet',
          message: 'Save a movie and it will appear here.',
        );
      }

      return MovieGrid(movies: controller.favorites, controller: controller);
    });
  }
}

class MovieGrid extends StatelessWidget {
  const MovieGrid({required this.movies, required this.controller, super.key});

  final List<Movie> movies;
  final MovieController controller;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 220 + (index % 6) * 45),
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 16 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Obx(
            () => MovieTile(
              movie: movie,
              isFavorite: controller.isFavorite(movie),
              onFavoritePressed: () => controller.toggleFavorite(movie),
              onTap: () => Get.to(() => DetailsView(movie: movie)),
            ),
          ),
        );
      },
    );
  }
}
