import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart';
import 'screens/gender_screen.dart';
import 'screens/age_screen.dart';
import 'screens/universities_screen.dart';
import 'screens/weather_screen.dart';
import 'screens/pokemon_screen.dart';
import 'screens/news_screen.dart';
import 'screens/about_screen.dart';

void main() {
  runApp(const ToolboxApp());
}

final navigatorKey = GlobalKey<_MainNavigatorState>();

class ToolboxApp extends StatelessWidget {
  const ToolboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toolbox App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A1A2E),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        scaffoldBackgroundColor: const Color(0xFF0F0F1A),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFF1A1A2E),
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      home: MainNavigator(key: navigatorKey),
    );
  }
}

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  static void goToTab(int index) {
    navigatorKey.currentState?.goToTab(index);
  }

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _currentIndex = 0;

  void goToTab(int index) => setState(() => _currentIndex = index);

  final List<Widget> _screens = const [
    HomeScreen(),
    GenderScreen(),
    AgeScreen(),
    UniversitiesScreen(),
    WeatherScreen(),
    PokemonScreen(),
    NewsScreen(),
    AboutScreen(),
  ];

  final List<NavigationDestination> _destinations = const [
    NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home),
        label: 'Inicio'),
    NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: 'Género'),
    NavigationDestination(
        icon: Icon(Icons.cake_outlined),
        selectedIcon: Icon(Icons.cake),
        label: 'Edad'),
    NavigationDestination(
        icon: Icon(Icons.school_outlined),
        selectedIcon: Icon(Icons.school),
        label: 'Univers.'),
    NavigationDestination(
        icon: Icon(Icons.cloud_outlined),
        selectedIcon: Icon(Icons.cloud),
        label: 'Clima'),
    NavigationDestination(
        icon: Icon(Icons.catching_pokemon_outlined),
        selectedIcon: Icon(Icons.catching_pokemon),
        label: 'Pokémon'),
    NavigationDestination(
        icon: Icon(Icons.newspaper_outlined),
        selectedIcon: Icon(Icons.newspaper),
        label: 'Noticias'),
    NavigationDestination(
        icon: Icon(Icons.info_outline),
        selectedIcon: Icon(Icons.info),
        label: 'Acerca'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: _destinations,
        backgroundColor: const Color(0xFF1A1A2E),
        indicatorColor: const Color(0xFF6C63FF).withValues(alpha: 0.3),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6C63FF));
          }
          return GoogleFonts.poppins(fontSize: 10, color: Colors.white54);
        }),
      ),
    );
  }
}
