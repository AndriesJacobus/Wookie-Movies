import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/movies/providers/movie_provider.dart';
import 'features/movies/screens/splash_screen.dart';
import 'features/movies/bloc/movies_bloc/movies_bloc.dart';
import 'features/movies/bloc/movies_event/movies_event.dart';
import 'core/utils/bloc_observer.dart';
import 'shared/widgets/network_aware_widget.dart';

void main() {
  // Set up BLoC observer for enhanced error handling and debugging
  Bloc.observer = AppBlocObserver();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MoviesBloc>(
          create: (context) => MoviesBloc()..add(const FetchMovies()),
        ),
      ],
      child: ChangeNotifierProvider(
        create: (context) => MovieProvider(),
        child: MaterialApp(
          title: 'Wookie Movies',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF8B4513), // Wookiee brown
              brightness: Brightness.light,
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: const Color(0xFF8B4513),
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
              titleTextStyle:
                  ThemeData.light().textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
            ),
            cardTheme: CardTheme(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            chipTheme: ChipThemeData(
              backgroundColor: const Color(0xFF8B4513).withOpacity(0.1),
              labelStyle: const TextStyle(color: Color(0xFF8B4513)),
            ),
            textTheme: const TextTheme(
              titleLarge: TextStyle(
                color: Color(0xFF8B4513),
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
              titleMedium: TextStyle(
                color: Color(0xFF8B4513),
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
              bodyLarge: TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
              bodyMedium: TextStyle(
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
          builder: (context, child) {
            return NetworkAwareWidget(
              child: child ?? const SizedBox(),
            );
          },
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
