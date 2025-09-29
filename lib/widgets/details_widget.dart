import 'package:flutter/material.dart';
import 'package:glowbal/models/movie_item.dart';
import 'package:url_launcher/url_launcher.dart';

/// Builds the movie details widget displaying title, info chips, trailer button,
/// additional action icons, overview, cast, creators, and footer note.
Widget buildMovieDetails(
  BuildContext context,
  MovieItem movie,
  String? trailerUrl,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // Movie title with release year, centered and prominent
      Text(
        '${movie.title} (${movie.releaseYear})',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      const SizedBox(height: 8),

      // Info chips row: age rating, duration, quality, rating, closed captions
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _infoChip('16+'),
          _dotSeparator(),
          _infoChip(_formatDuration(movie.runtime)),
          _dotSeparator(),
          _infoChip('HD'),
          _dotSeparator(),
          _infoChip('7.4'), // This could be parameterized from movie.rating
          _dotSeparator(),
          _infoChip('CC'),
        ],
      ),
      const SizedBox(height: 8),

      // Genres and year info centered
      Text(
        '${movie.releaseYear} • ${movie.genres.join(" • ")}',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white70, fontSize: 16),
      ),
      const SizedBox(height: 16),

      // Play trailer button enabled only if trailerUrl is available
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: trailerUrl != null ? () => _launchURL(trailerUrl) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.play_arrow, size: 28, color: Colors.black),
              SizedBox(width: 8),
              Text('Play', style: TextStyle(fontSize: 20, color: Colors.black)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),

      // Row of action icons - watchlist, trailer, download
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: const Icon(Icons.bookmark_add_outlined, color: Colors.white),
            tooltip: 'Watchlist',
            onPressed: () {}, // Add watchlist feature here
          ),
          IconButton(
            icon: const Icon(
              Icons.ondemand_video_outlined,
              color: Colors.white,
            ),
            tooltip: 'Trailer',
            onPressed: trailerUrl != null ? () => _launchURL(trailerUrl) : null,
          ),
          IconButton(
            icon: const Icon(Icons.download_outlined, color: Colors.white),
            tooltip: 'Download',
            onPressed: () {}, // Add download feature here
          ),
        ],
      ),
      const SizedBox(height: 24),

      // Movie overview text with justified alignment
      Text(
        movie.overview,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 16,
          height: 1.4,
        ),
        textAlign: TextAlign.justify,
      ),
      const SizedBox(height: 24),

      // Display cast if available
      if (movie.cast.isNotEmpty) _infoSection('Starring:', movie.cast),

      // Display creators/directors if available
      if (movie.directors.isNotEmpty)
        _infoSection('Creators:', movie.directors),

      const SizedBox(height: 24),

      // Footer copyright note
      const Text(
        '© 2025 Glowbal Network, All rights reserved',
        style: TextStyle(color: Colors.white38, fontSize: 12),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 16),
    ],
  );
}

/// Formats runtime duration in hours and minutes like "1h 35m".
String _formatDuration(int? runtime) {
  if (runtime == null) return '--';
  final hours = runtime ~/ 60;
  final minutes = runtime % 60;
  return '${hours}h ${minutes}m';
}

/// Creates a styled chip widget with a label.
Widget _infoChip(String label) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: Colors.grey[800],
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      label,
      style: const TextStyle(color: Colors.white, fontSize: 14),
    ),
  );
}

/// Creates a small circular dot separator icon.
Widget _dotSeparator() {
  return const Padding(
    padding: EdgeInsets.symmetric(horizontal: 6),
    child: Icon(Icons.brightness_1, size: 6, color: Colors.white70),
  );
}

/// Builds an information section with a title and comma separated list of items.
Widget _infoSection(String title, List<String> items) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 4),
      Text(items.join(', '), style: const TextStyle(color: Colors.white70)),
      const SizedBox(height: 16),
    ],
  );
}

/// Launches the given URL string in the device's default browser or app.
void _launchURL(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  } else {
    debugPrint('Could not launch $url');
  }
}
