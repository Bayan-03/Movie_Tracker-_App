import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/movie_controller.dart';
import '../database/movie_database.dart';
import '../models/movie.dart';
import 'widgets/poster_image.dart';

class DetailsView extends StatelessWidget {
  const DetailsView({required this.movie, super.key});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MovieController>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            pinned: true,
            expandedHeight: 380,
            actions: [
              FutureBuilder<bool>(
                future: MovieDatabase.instance.isFavorite(movie.id),
                builder: (context, snapshot) {
                  final databaseFavorite = snapshot.data ?? false;
                  return Obx(() {
                    final isFavorite =
                        controller.isFavorite(movie) || databaseFavorite;
                    return IconButton(
                      tooltip: isFavorite
                          ? 'Remove from favorites'
                          : 'Add to favorites',
                      onPressed: () => controller.toggleFavorite(movie),
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.redAccent : null,
                      ),
                    );
                  });
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                movie.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PosterImage(imageUrl: movie.backdropUrl, fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xFF101114)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    _RatingChip(rating: movie.voteAverage),
                    const SizedBox(width: 12),
                    if (movie.year.isNotEmpty)
                      Text(
                        movie.year,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Overview', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                Text(
                  movie.overview.isEmpty
                      ? 'No description is available for this movie.'
                      : movie.overview,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    height: 1.5,
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingChip extends StatelessWidget {
  const _RatingChip({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: const Icon(Icons.star, size: 18, color: Colors.amber),
      label: Text(rating.toStringAsFixed(1)),
    );
  }
}
