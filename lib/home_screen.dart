// home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'widgets/search_bar_widget.dart';
import 'widgets/movie_grid_widget.dart';
import 'widgets/loading_widget.dart';
import 'widgets/error_widget.dart';
import 'widgets/empty_state_widget.dart';
import 'cubit/movie_cubit.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Builder(
            builder: (context) {
              final cubit = context.read<MovieCubit>();
              final controller = TextEditingController();
              return SearchBarWidget(
                controller: controller,
                onChanged: cubit.onSearchChanged,
              );
            },
          ),
          const Expanded(child: _SearchContent()),
        ],
      ),
    );
  }
}

class _SearchContent extends StatelessWidget {
  const _SearchContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovieCubit, MovieState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const LoadingWidget();
        }

        if (state.errorMessage != null) {
          return ErrorDisplayWidget(
            message: state.errorMessage!,
            onRetry: () {
              final last = state.lastQuery;
              if (last != null && last.isNotEmpty) {
                context.read<MovieCubit>().performSearch(last);
              }
            },
          );
        }

        if (state.results.isEmpty) {
          return const EmptyStateWidget(
            message: 'Start typing to search for movies and TV shows',
          );
        }

        return MovieGridWidget(onMovieTap: (movie) {});
      },
    );
  }
}
