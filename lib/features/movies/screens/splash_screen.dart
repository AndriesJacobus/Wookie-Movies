import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import '../bloc/movies_bloc/movies_bloc.dart';
import '../bloc/movies_event/movies_event.dart';
import '../bloc/movies_state/movies_state.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigatedToHome = false;

  @override
  void initState() {
    super.initState();
    // Trigger data loading
    context.read<MoviesBloc>().add(const FetchMovies());

    // Ensure we show splash for at least 2 seconds
    Timer(const Duration(seconds: 2), () {
      _navigateToHomeIfDataLoaded();
    });
  }

  void _navigateToHomeIfDataLoaded() {
    // Only navigate once
    if (_navigatedToHome) return;

    final state = context.read<MoviesBloc>().state;

    if (state is MoviesLoaded || state is MoviesError) {
      setState(() {
        _navigatedToHome = true;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF506D3A),
      body: BlocListener<MoviesBloc, MoviesState>(
        listener: (context, state) {
          // When data is loaded, check if we can navigate
          if ((state is MoviesLoaded || state is MoviesError) &&
              !_navigatedToHome) {
            _navigateToHomeIfDataLoaded();
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/banner.png',
              height: MediaQuery.of(context).size.height,
              fit: BoxFit.cover,
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Wookie Movies',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                      shadows: [
                        Shadow(
                          offset: const Offset(2, 2),
                          blurRadius: 3.0,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  BlocBuilder<MoviesBloc, MoviesState>(
                    builder: (context, state) {
                      if (state is MoviesLoading) {
                        return const CircularProgressIndicator(
                          color: Colors.white,
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
