// main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glowbal/cubit/movie_cubit.dart'; // import detail cubit
import 'package:glowbal/services/movie_api_service.dart';
import 'package:glowbal/home_screen.dart';

void main() {
  final movieApiService = MovieApiService();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => MovieCubit(movieApiService)),
        BlocProvider(create: (_) => MovieDetailCubit(movieApiService)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TMDb Movie Search',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'TMDb Movie Search'),
    );
  }
}
