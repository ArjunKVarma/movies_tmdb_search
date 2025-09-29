import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import '../models/movie_item.dart';
import '../services/movie_api_service.dart';

/// Represents the state of the movie search screen
class MovieState {
  final List<MovieItem> results; // List of search results
  final bool isLoading; // Indicates if a search is in progress
  final String? errorMessage; // Error message if any error occurred

  /// Stores the last query used to search (useful for retrying)
  final String? lastQuery;

  const MovieState({
    this.results = const [],
    this.isLoading = false,
    this.errorMessage,
    this.lastQuery,
  });

  /// Returns a copy of the current state with updated values
  MovieState copyWith({
    List<MovieItem>? results,
    bool? isLoading,
    String? errorMessage,
    String? lastQuery,
  }) {
    return MovieState(
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      // errorMessage can be cleared by passing null
      errorMessage: errorMessage,
      lastQuery: lastQuery ?? this.lastQuery,
    );
  }
}

/// Cubit to manage movie search state and interactions
class MovieCubit extends Cubit<MovieState> {
  final MovieApiService _movieApiService;
  Timer? _debounceTimer;

  MovieCubit(this._movieApiService) : super(const MovieState());

  /// Called on every change in search input, with debounce to limit API calls
  void onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      performSearch(query);
    });
  }

  /// Performs the actual API search call and updates the state accordingly
  Future<void> performSearch(String query) async {
    final trimmed = query.trim();

    // If query is empty, clear results and lastQuery
    if (trimmed.isEmpty) {
      emit(
        const MovieState(
          results: [],
          isLoading: false,
          errorMessage: null,
          lastQuery: null,
        ),
      );
      return;
    }

    // Emit loading state with lastQuery stored
    emit(
      state.copyWith(isLoading: true, errorMessage: null, lastQuery: trimmed),
    );

    try {
      // Fetch search results from API service
      final results = await _movieApiService.searchMovies(trimmed);
      emit(state.copyWith(results: results, isLoading: false));
    } catch (e) {
      // On error, emit error message and stop loading
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    _movieApiService.dispose();
    return super.close();
  }
}

/// State class for the detailed movie or TV information screen
class MovieDetailState {
  final MovieItem? detailedItem; // The movie or TV item details
  final bool isLoading; // Loading indicator for detail fetch
  final String? errorMessage; // Error if encountered during fetch

  const MovieDetailState({
    this.detailedItem,
    this.isLoading = false,
    this.errorMessage,
  });

  /// Copies the current state and optionally updates fields
  MovieDetailState copyWith({
    MovieItem? detailedItem,
    bool? isLoading,
    String? errorMessage,
  }) {
    return MovieDetailState(
      detailedItem: detailedItem ?? this.detailedItem,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

/// Cubit for loading detailed info for a selected movie or TV show
class MovieDetailCubit extends Cubit<MovieDetailState> {
  final MovieApiService _movieApiService;

  MovieDetailCubit(this._movieApiService) : super(const MovieDetailState());

  /// Fetches detailed movie or TV information by ID and media type
  Future<void> fetchMovieOrTvDetails(int id, String mediaType) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final detailedItem = await _movieApiService.fetchMovieOrTvDetails(
        id,
        mediaType,
      );
      emit(state.copyWith(detailedItem: detailedItem, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _movieApiService.dispose();
    return super.close();
  }
}
