import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/movie_item.dart';

/// Individual movie/TV show card widget for the grid display
/// Shows poster image, title, rating, and release year
class MovieCardWidget extends StatelessWidget {
  /// The movie data to display
  final MovieItem movie;

  /// Optional callback when the card is tapped
  /// Used for navigation to detail screens
  final VoidCallback? onTap;

  const MovieCardWidget({super.key, required this.movie, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          // Dark grey background for the card
          color: Colors.grey[900],
          // Rounded corners for modern look
          borderRadius: BorderRadius.circular(12.0),
          // Subtle border to separate cards
          border: Border.all(color: Colors.grey[700]!, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top section: Movie poster image
            _buildPosterImage(),
            // Bottom section: Movie information
            _buildMovieInfo(),
          ],
        ),
      ),
    );
  }

  /// Builds the poster image section (top 3/5 of the card)
  Widget _buildPosterImage() {
    return Expanded(
      flex: 3, // Takes up 3/5 of the available space
      child: ClipRRect(
        // Round only the top corners to match card design
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12.0)),
        child:
            movie.posterUrl != null
                ? CachedNetworkImage(
                  imageUrl: movie.posterUrl!,
                  fit:
                      BoxFit
                          .cover, // Fill the container while maintaining aspect ratio
                  // Show loading spinner while image loads
                  placeholder: (context, url) => _buildPlaceholder(),
                  // Show movie icon if image fails to load
                  errorWidget: (context, url, error) => _buildErrorWidget(),
                )
                : _buildErrorWidget(), // Show error widget if no poster URL
      ),
    );
  }

  /// Loading placeholder shown while poster image is downloading
  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey[800],
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
    );
  }

  /// Error widget shown when poster image fails to load
  Widget _buildErrorWidget() {
    return Container(
      color: Colors.grey[800],
      child: const Icon(Icons.movie, color: Colors.white, size: 40),
    );
  }

  /// Builds the movie information section (bottom 2/5 of the card)
  Widget _buildMovieInfo() {
    return Expanded(
      flex: 2, // Takes up 2/5 of the available space
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Movie title
            _buildTitle(),
            const SizedBox(height: 4),
            // Rating and release year
            _buildRatingAndYear(),
          ],
        ),
      ),
    );
  }

  /// Builds the movie title text
  Widget _buildTitle() {
    return Text(
      movie.title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
      maxLines: 2, // Limit to 2 lines to prevent overflow
      overflow: TextOverflow.ellipsis, // Show "..." if text is too long
    );
  }

  /// Builds the rating and release year row
  Widget _buildRatingAndYear() {
    // Don't show anything if both rating and year are missing
    if (movie.voteAverage == null && movie.releaseYear.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        // Star rating section
        if (movie.voteAverage != null) ...[
          const Icon(Icons.star, color: Colors.amber, size: 16),
          const SizedBox(width: 4),
          Text(
            movie.voteAverage!.toStringAsFixed(1), // Show 1 decimal place
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
        // Spacing between rating and year
        if (movie.voteAverage != null && movie.releaseYear.isNotEmpty)
          const SizedBox(width: 8),
        // Release year section
        if (movie.releaseYear.isNotEmpty)
          Expanded(
            child: Text(
              movie.releaseYear,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}
