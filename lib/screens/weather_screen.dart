import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  bool _loading = true;
  Map<String, dynamic>? _weather;
  String? _error;

  // Santo Domingo, RD coordinates
  static const double _lat = 18.4861;
  static const double _lon = -69.9312;
  static const String _city = 'Santo Domingo, RD';

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Open-Meteo API - free, no key needed
      const url =
          'https://api.open-meteo.com/v1/forecast?latitude=$_lat&longitude=$_lon'
          '&current=temperature_2m,relative_humidity_2m,apparent_temperature,'
          'precipitation,weather_code,wind_speed_10m,wind_direction_10m'
          '&daily=temperature_2m_max,temperature_2m_min,weather_code,precipitation_sum'
          '&timezone=America/Santo_Domingo&forecast_days=5';

      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        setState(() {
          _weather = jsonDecode(res.body);
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Error ${res.statusCode}';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Sin conexión: $e';
        _loading = false;
      });
    }
  }

  String _getWeatherEmoji(int code) {
    if (code == 0) return '☀️';
    if (code <= 3) return '⛅';
    if (code <= 49) return '🌫️';
    if (code <= 67) return '🌧️';
    if (code <= 77) return '❄️';
    if (code <= 82) return '🌦️';
    if (code <= 99) return '⛈️';
    return '🌤️';
  }

  String _getWeatherDesc(int code) {
    if (code == 0) return 'Despejado';
    if (code == 1) return 'Principalmente despejado';
    if (code == 2) return 'Parcialmente nublado';
    if (code == 3) return 'Nublado';
    if (code <= 49) return 'Neblina';
    if (code <= 55) return 'Llovizna';
    if (code <= 65) return 'Lluvia';
    if (code <= 77) return 'Nieve';
    if (code <= 82) return 'Chubascos';
    if (code <= 99) return 'Tormenta';
    return 'Variable';
  }

  String _getDayName(String dateStr, int index) {
    if (index == 0) return 'Hoy';
    if (index == 1) return 'Mañana';
    final date = DateTime.parse(dateStr);
    const days = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    return days[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Clima en RD'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchWeather,
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4FACFE)))
          : _error != null
              ? _ErrorView(message: _error!, onRetry: _fetchWeather)
              : _WeatherContent(
                  weather: _weather!,
                  city: _city,
                  getEmoji: _getWeatherEmoji,
                  getDesc: _getWeatherDesc,
                  getDayName: _getDayName,
                ),
    );
  }
}

class _WeatherContent extends StatelessWidget {
  final Map<String, dynamic> weather;
  final String city;
  final String Function(int) getEmoji;
  final String Function(int) getDesc;
  final String Function(String, int) getDayName;

  const _WeatherContent({
    required this.weather,
    required this.city,
    required this.getEmoji,
    required this.getDesc,
    required this.getDayName,
  });

  @override
  Widget build(BuildContext context) {
    final current = weather['current'] ?? {};
    final daily = weather['daily'] ?? {};
    final temp = (current['temperature_2m'] ?? 0).toStringAsFixed(0);
    final feelsLike = (current['apparent_temperature'] ?? 0).toStringAsFixed(0);
    final humidity = current['relative_humidity_2m'] ?? 0;
    final windSpeed = (current['wind_speed_10m'] ?? 0).toStringAsFixed(0);
    final weatherCode = (current['weather_code'] ?? 0) as int;
    final precipitation = (current['precipitation'] ?? 0.0);

    final dates = (daily['time'] as List?)?.cast<String>() ?? [];
    final maxTemps = (daily['temperature_2m_max'] as List?) ?? [];
    final minTemps = (daily['temperature_2m_min'] as List?) ?? [];
    final dayCodes = (daily['weather_code'] as List?) ?? [];

    return SingleChildScrollView(
      child: Column(
        children: [
          // Main weather card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF4FACFE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4FACFE).withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(city,
                    style: GoogleFonts.poppins(
                        color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 8),
                Text(
                  getEmoji(weatherCode),
                  style: const TextStyle(fontSize: 80),
                ),
                Text(
                  '$temp°C',
                  style: GoogleFonts.poppins(
                    fontSize: 64,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                Text(
                  getDesc(weatherCode),
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _WeatherStat(
                        icon: Icons.thermostat,
                        label: 'Sensación',
                        value: '$feelsLike°C'),
                    _WeatherStat(
                        icon: Icons.water_drop,
                        label: 'Humedad',
                        value: '$humidity%'),
                    _WeatherStat(
                        icon: Icons.air,
                        label: 'Viento',
                        value: '$windSpeed km/h'),
                    _WeatherStat(
                        icon: Icons.umbrella,
                        label: 'Precip.',
                        value: '${precipitation}mm'),
                  ],
                ),
              ],
            ),
          ),

          // 5-day forecast
          if (dates.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Pronóstico 5 días',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 130,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: dates.length,
                itemBuilder: (ctx, i) {
                  final code = (dayCodes[i] ?? 0) as int;
                  final max = (maxTemps[i] ?? 0.0).toStringAsFixed(0);
                  final min = (minTemps[i] ?? 0.0).toStringAsFixed(0);
                  return _DayCard(
                    day: getDayName(dates[i], i),
                    emoji: getEmoji(code),
                    max: max,
                    min: min,
                    isToday: i == 0,
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Info footer
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 16, color: Colors.white38),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Datos de Open-Meteo • Lat: 18.49° N, Lon: 69.93° O',
                      style: GoogleFonts.poppins(
                          color: Colors.white38, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _WeatherStat(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(value,
            style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13)),
        Text(label,
            style: GoogleFonts.poppins(color: Colors.white60, fontSize: 10)),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  final String day;
  final String emoji;
  final String max;
  final String min;
  final bool isToday;

  const _DayCard({
    required this.day,
    required this.emoji,
    required this.max,
    required this.min,
    this.isToday = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: isToday
            ? const Color(0xFF4FACFE).withValues(alpha: 0.2)
            : Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isToday
              ? const Color(0xFF4FACFE).withValues(alpha: 0.5)
              : Colors.transparent,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text(day,
              style: GoogleFonts.poppins(
                  color: isToday ? const Color(0xFF4FACFE) : Colors.white60,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          Text(emoji, style: const TextStyle(fontSize: 28)),
          Text(
            '$max°',
            style: GoogleFonts.poppins(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
          ),
          Text(
            '$min°',
            style: GoogleFonts.poppins(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: Colors.white38),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: Colors.white60)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4FACFE)),
            ),
          ],
        ),
      ),
    );
  }
}
