import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glowbal/cubit/movie_cubit.dart';
import 'package:glowbal/movie_details_page.dart';
import 'package:glowbal/widgets/empty_state_widget.dart';
import 'package:glowbal/widgets/error_widget.dart';
import 'package:glowbal/widgets/loading_widget.dart';
import '../models/movie_item.dart';

/// Widget displaying a grid of movie posters based on search results.
/// Handles loading, error, and empty states with BlocBuilder listening to MovieCubit.
class MovieGridWidget extends StatelessWidget {
  final ValueChanged<MovieItem>? onMovieTap;

  const MovieGridWidget({super.key, this.onMovieTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovieCubit, MovieState>(
      builder: (context, state) {
        if (state.isLoading) {
          // Show a loading spinner while searching
          return const LoadingWidget();
        }

        if (state.errorMessage != null) {
          // Show error UI with retry option when search fails
          return ErrorDisplayWidget(
            message: state.errorMessage!,
            onRetry: () {
              final query = state.lastQuery ?? '';
              if (query.isNotEmpty) {
                context.read<MovieCubit>().performSearch(query);
              }
            },
          );
        }

        if (state.results.isEmpty) {
          // Show an empty state prompt if no search results or no input yet
          return const EmptyStateWidget(
            message: 'Start typing to search for movies and TV shows',
          );
        }

        // Display a grid of movie posters
        return GridView.builder(
          padding: const EdgeInsets.all(16.0),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, // 3 posters per row
            crossAxisSpacing: 16.0,
            mainAxisSpacing: 16.0,
            childAspectRatio: 0.55, // portrait poster shape
          ),
          itemCount: state.results.length,
          itemBuilder: (context, index) {
            final movie = state.results[index];
            final posterUrl = movie.posterUrl ?? '';

            return GestureDetector(
              onTap: () {
                // Trigger load of movie details before navigation
                context.read<MovieDetailCubit>().fetchMovieOrTvDetails(
                  movie.id,
                  movie.mediaType,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MovieDetailPage(
                      movieId: movie.id,
                      mediaType: movie.mediaType,
                    ),
                  ),
                );
                // Optional callback to parent widget
                if (onMovieTap != null) onMovieTap!(movie);
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: posterUrl.isNotEmpty
                      ? Image.network(
                          posterUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                color: Colors.white,
                              ),
                            );
                          },
                        )
                      : const Center(
                          child: Icon(Icons.broken_image, color: Colors.white),
                        ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
