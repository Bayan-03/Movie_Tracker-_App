import 'package:flutter/material.dart';

class PosterImage extends StatelessWidget {
  const PosterImage({
    required this.imageUrl,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String imageUrl;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return const _PosterPlaceholder();
    }

    return Image.network(
      imageUrl,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }

        return const _PosterPlaceholder(isLoading: true);
      },
      errorBuilder: (context, error, stackTrace) {
        return const _PosterPlaceholder();
      },
    );
  }
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder({this.isLoading = false});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF242832),
      child: Center(
        child: isLoading
            ? const CircularProgressIndicator(strokeWidth: 2)
            : const Icon(Icons.movie_creation_outlined, color: Colors.white38),
      ),
    );
  }
}
