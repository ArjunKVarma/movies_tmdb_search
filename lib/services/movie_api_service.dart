import 'package:dio/dio.dart';
import '../models/movie_item.dart';

/// Service class to interact with TMDb API for movie search and details.
/// Uses Dio HTTP client for network calls with error handling.
class MovieApiService {
  static const String _baseUrl = 'https://api.themoviedb.org/3';
  static const String _apiKey = 'YOUR_TMDB_API_KEY';

  late final Dio _dio;

  /// Initializes Dio with base options: base URL, timeouts, etc.
  MovieApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
  }

  /// Searches movies and TV shows using TMDb's multi-search endpoint.
  /// Filters out person results and converts JSON to MovieItem.
  /// Throws on network or parsing errors.
  Future<List<MovieItem>> searchMovies(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    try {
      final response = await _dio.get(
        '/search/multi',
        queryParameters: {
          'api_key': _apiKey,
          'query': trimmed,
          'include_adult': false,
          'language': 'en-US',
          'page': 1,
        },
      );

      if (response.statusCode == 200) {
        final results = response.data['results'] as List<dynamic>?;
        if (results != null) {
          // Filter out results with media_type "person" and parse others
          return results
              .where((item) => item['media_type'] != 'person')
              .map((item) => MovieItem.fromJson(item as Map<String, dynamic>))
              .toList();
        }
      }
      return [];
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (_) {
      throw Exception('An unexpected error occurred');
    }
  }

  /// Fetches detailed movie or TV show data by ID and mediaType ("movie" or "tv").
  /// Parses credits (cast/directors) and YouTube trailer URLs.
  Future<MovieItem> fetchMovieOrTvDetails(int id, String mediaType) async {
    try {
      final endpoint = (mediaType == 'movie')
          ? '/movie/$id'
          : (mediaType == 'tv' ? '/tv/$id' : null);

      if (endpoint == null) {
        throw Exception('Unsupported media type: $mediaType');
      }

      final response = await _dio.get(
        endpoint,
        queryParameters: {
          'api_key': _apiKey,
          'language': 'en-US',
          'append_to_response': 'credits,videos',
        },
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        // Create base item from JSON
        final baseItem = MovieItem.fromJson(data);

        // Parse cast and directors from credits
        final credits = data['credits'] ?? {};
        final cast =
            (credits['cast'] as List<dynamic>?)
                ?.map((c) => c['name'] as String)
                .toList() ??
            [];
        final directors =
            (credits['crew'] as List<dynamic>?)
                ?.where((crew) => crew['job'] == 'Director')
                .map((d) => d['name'] as String)
                .toList() ??
            [];

        // Parse YouTube trailer URLs
        final videos = data['videos'] ?? {};
        final trailerUrls =
            (videos['results'] as List<dynamic>?)
                ?.where(
                  (video) =>
                      video['site'] == 'YouTube' && video['type'] == 'Trailer',
                )
                .map(
                  (video) => 'https://www.youtube.com/watch?v=${video['key']}',
                )
                .toList() ??
            [];

        // Return full movie item with detailed info
        return MovieItem(
          id: baseItem.id,
          mediaType: baseItem.mediaType,
          title: baseItem.title,
          overview: baseItem.overview,
          posterPath: baseItem.posterPath,
          backdropPath: baseItem.backdropPath,
          voteAverage: baseItem.voteAverage,
          releaseDate: baseItem.releaseDate,
          runtime: baseItem.runtime,
          genres: baseItem.genres,
          tagline: baseItem.tagline,
          status: baseItem.status,
          homepage: baseItem.homepage,
          imdbId: baseItem.imdbId,
          budget: baseItem.budget,
          revenue: baseItem.revenue,
          trailerUrls: trailerUrls,
          cast: cast,
          directors: directors,
        );
      } else {
        throw Exception('Failed to load details');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (_) {
      throw Exception('An unexpected error occurred');
    }
  }

  /// Maps Dio exceptions to user-friendly error messages.
  Exception _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Connection timeout. Please try again.');
      case DioExceptionType.unknown:
        return Exception('No internet connection.');
      default:
        return Exception('Something went wrong. Please try again.');
    }
  }

  /// Disposes Dio client to free resources
  void dispose() {
    _dio.close();
  }
}
