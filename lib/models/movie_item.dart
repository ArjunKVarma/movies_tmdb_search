/// Represents a movie or TV show item from TMDb API
/// This model handles both movies and TV shows with their common properties
class MovieItem {
  /// Unique identifier from TMDb
  final int id;

  /// Type of media: 'movie', 'tv', or 'person'
  /// We filter out 'person' in our search results
  final String mediaType;

  /// Display title - uses 'title' for movies, 'name' for TV shows
  final String title;

  /// Plot summary or description
  final String overview;

  /// Relative path to poster image (342px width)
  /// Null if no poster is available
  final String? posterPath;

  /// Relative path to backdrop image (780px width)
  /// Used for detail screens or hero images
  final String? backdropPath;

  /// Average rating from 0-10 (can be null)
  /// Displayed with star icon in UI
  final double? voteAverage;

  /// Release date in YYYY-MM-DD format
  /// For movies: release_date, for TV: first_air_date
  final String? releaseDate;

  /// Runtime in minutes (for movies) or average runtime (for TV episodes)
  /// Null if not available
  final int? runtime;

  /// List of genres (e.g. Action, Drama)
  /// Extracted from TMDb genres array
  final List<String> genres;

  /// Short tagline or slogan for the movie/show
  final String? tagline;

  /// Production status (e.g. Released, In Production, Ended)
  final String? status;

  /// Official homepage URL if available
  final String? homepage;

  /// IMDb ID reference for linking to IMDb
  final String? imdbId;

  /// Budget in USD (movies only)
  final int? budget;

  /// Revenue in USD (movies only)
  final int? revenue;

  /// YouTube trailer links extracted from /videos endpoint
  final List<String> trailerUrls;

  /// Simple list of main cast names
  final List<String> cast;

  /// List of director names from crew data
  final List<String> directors;

  const MovieItem({
    required this.id,
    required this.mediaType,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    this.voteAverage,
    this.releaseDate,
    this.runtime,
    this.genres = const [],
    this.tagline,
    this.status,
    this.homepage,
    this.imdbId,
    this.budget,
    this.revenue,
    this.trailerUrls = const [],
    this.cast = const [],
    this.directors = const [],
  });

  /// Full URL for poster image using TMDb CDN
  /// Returns null if posterPath is null
  String? get posterUrl =>
      posterPath != null ? 'https://image.tmdb.org/t/p/w342$posterPath' : null;

  /// Full URL for backdrop image using TMDb CDN
  /// Returns null if backdropPath is null
  String? get backdropUrl =>
      backdropPath != null
          ? 'https://image.tmdb.org/t/p/w780$backdropPath'
          : null;

  /// Extracts year from release date for display
  /// Returns empty string if no date available
  String get releaseYear {
    if (releaseDate == null || releaseDate!.isEmpty) return '';
    return releaseDate!.split('-')[0];
  }

  /// Creates MovieItem from TMDb API JSON response
  /// Handles different field names for movies vs TV shows
  factory MovieItem.fromJson(Map<String, dynamic> json) {
    // Determine media type, default to 'movie' if not specified
    final mediaType = (json['media_type'] as String?) ?? 'movie';

    // Extract title based on media type
    // Movies use 'title', TV shows use 'name'
    String title = '';
    if (mediaType == 'movie') {
      title = (json['title'] as String?) ?? 'Unknown Movie';
    } else if (mediaType == 'tv') {
      title = (json['name'] as String?) ?? 'Unknown TV Show';
    } else {
      // Fallback for other types
      title = (json['name'] as String?) ?? 'Unknown';
    }

    return MovieItem(
      id: (json['id'] as num).toInt(),
      mediaType: mediaType,
      title: title,
      overview: (json['overview'] as String?) ?? 'No overview available',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      // Movies use 'release_date', TV shows use 'first_air_date'
      releaseDate:
          (json['release_date'] as String?) ??
          (json['first_air_date'] as String?),
      runtime: json['runtime'] as int?,
      genres:
          (json['genres'] as List<dynamic>?)
              ?.map((g) => g['name'] as String)
              .toList() ??
          [],
      tagline: json['tagline'] as String?,
      status: json['status'] as String?,
      homepage: json['homepage'] as String?,
      imdbId: json['imdb_id'] as String?,
      budget: json['budget'] as int?,
      revenue: json['revenue'] as int?,
      // For trailers, you usually fetch from /videos separately
      trailerUrls: const [],
      // Cast and crew also come from /credits endpoint
      cast: const [],
      directors: const [],
    );
  }
}
