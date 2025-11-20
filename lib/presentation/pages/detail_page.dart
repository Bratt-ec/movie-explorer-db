import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moviedb_app/core/l10n/app_localizations.dart';
import 'package:moviedb_app/presentation/widgets/animated_widgets.dart';
import '../../domain/entities/movie.dart';
import '../../core/constants/api_constants.dart';
import '../bloc/favorites/favorites_bloc.dart';

class DetailPage extends StatelessWidget {
  final Movie movie;

  const DetailPage({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      floatingActionButton: BlocBuilder<FavoritesBloc, FavoritesState>(
        builder: (context, state) {
          bool isFavorite = false;
          if (state is FavoritesLoaded) {
            isFavorite = state.movies.any((m) => m.id == movie.id);
          }
          return FloatingActionButton(
            onPressed: () {
              context.read<FavoritesBloc>().add(ToggleFavoriteEvent(movie));
            },
            backgroundColor: isFavorite ? colorScheme.primary : colorScheme.surfaceContainerHigh,
            foregroundColor: isFavorite ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
            elevation: 2,
            child: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
          );
        },
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            expandedHeight: 500,
            stretch: true,
            backgroundColor: colorScheme.surface,
            leading: const SolidBackButton(),
            leadingWidth: 80,
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              titlePadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              centerTitle: false,
              title: Text(
                movie.title,
                style: textTheme.titleLarge?.copyWith(
                  color: Colors.white, // Always white on top of image
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Background Image
                  CachedNetworkImage(
                    imageUrl: '${ApiConstants.imageBaseUrl}${movie.posterPath}',
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: colorScheme.surfaceContainerHighest,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Icon(
                      Icons.broken_image,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  // Gradient Scrim for text readability
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.3),
                          Colors.black.withValues(alpha: 0.7),
                        ],
                        stops: const [0.6, 0.8, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              color: colorScheme.surface,
              padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 80.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      MovieInfoChip(
                        icon: Icons.star_rounded,
                        label: movie.voteAverage.toStringAsFixed(1),
                        color: colorScheme.primary,
                        onColor: colorScheme.onPrimary,
                      ),
                      const SizedBox(width: 12),
                      MovieInfoChip(
                        icon: Icons.calendar_today,
                        label: movie.releaseDate, // Year only
                        color: colorScheme.secondaryContainer,
                        onColor: colorScheme.onSecondaryContainer,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Overview Section
                  Text(
                    context.tr('storyline'),
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    movie.overview,
                    style: textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),

                  // You can add more sections here (Cast, Crew, etc.)
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class MovieInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color onColor;

  const MovieInfoChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: onColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: onColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}