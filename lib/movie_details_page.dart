import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glowbal/widgets/details_widget.dart';
import 'package:glowbal/cubit/movie_cubit.dart';
import '../models/movie_item.dart';

class MovieDetailPage extends StatelessWidget {
  final int movieId; // ID of the movie or TV show to display
  final String mediaType; // Media type identifier, e.g., "movie" or "tv"

  const MovieDetailPage({
    super.key,
    required this.movieId,
    required this.mediaType,
  });

  @override
  Widget build(BuildContext context) {
    // Trigger fetching movie or TV details when the widget is built
    context.read<MovieDetailCubit>().fetchMovieOrTvDetails(movieId, mediaType);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: BackButton(
          color: Colors.white,
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 0,
      ),
      body: BlocBuilder<MovieDetailCubit, MovieDetailState>(
        builder: (context, state) {
          if (state.isLoading) {
            // Show loading spinner while data is loading
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorMessage != null) {
            // Show error message and retry button if an error occurs
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => context
                        .read<MovieDetailCubit>()
                        .fetchMovieOrTvDetails(movieId, mediaType),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final MovieItem? movie = state.detailedItem;

          if (movie == null) {
            // Show message if no details found
            return const Center(
              child: Text(
                'No details found',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          // Use first trailer URL if available for trailer playback
          String? trailerUrl = movie.trailerUrls.isNotEmpty
              ? movie.trailerUrls[0]
              : null;

          return LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final screenHeight = constraints.maxHeight;
              final isTablet = screenWidth >= screenHeight;

              // Layout for tablets: poster on left and details on right
              if (isTablet && movie.posterUrl != null) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        flex: 4,
                        child: Image.network(
                          movie.posterUrl!,
                          fit: BoxFit.cover,
                          height: 600,
                          width: double.infinity,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Flexible(
                        flex: 6,
                        child: SingleChildScrollView(
                          child: buildMovieDetails(context, movie, trailerUrl),
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                // Mobile layout: poster on top, details below
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (movie.posterUrl != null)
                        Image.network(
                          movie.posterUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 400,
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: buildMovieDetails(context, movie, trailerUrl),
                      ),
                    ],
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }
}
