import 'package:flutter/material.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_home_page.dart';

export 'presentation/screens/cinestream_home_page.dart';

/// CineStream Movies Home Page entry point.
class MoviesHomePage extends StatelessWidget {
  const MoviesHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CineStreamHomePage();
  }
}
