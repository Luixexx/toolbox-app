import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';

class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  final _ctrl = TextEditingController(text: 'pikachu');
  bool _loading = false;
  Map<String, dynamic>? _pokemon;
  String? _error;
  final _player = AudioPlayer();
  bool _playing = false;

  @override
  void dispose() {
    _ctrl.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _fetchPokemon() async {
    final name = _ctrl.text.trim().toLowerCase();
    if (name.isEmpty) return;
    setState(() {
      _loading = true;
      _pokemon = null;
      _error = null;
    });
    try {
      final res = await http.get(
          Uri.parse('https://pokeapi.co/api/v2/pokemon/$name'));
      if (res.statusCode == 200) {
        setState(() {
          _pokemon = jsonDecode(res.body);
          _loading = false;
        });
      } else if (res.statusCode == 404) {
        setState(() {
          _error = 'Pokémon "$name" no encontrado';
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
        _error = 'Sin conexión a internet';
        _loading = false;
      });
    }
  }

  Future<void> _playCry() async {
    if (_pokemon == null) return;
    final cries = _pokemon!['cries'];
    final url = cries?['latest'] ?? cries?['legacy'];
    if (url == null) return;

    if (_playing) {
      await _player.stop();
      setState(() => _playing = false);
      return;
    }

    try {
      setState(() => _playing = true);
      await _player.play(UrlSource(url));
      _player.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _playing = false);
      });
    } catch (e) {
      setState(() => _playing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo reproducir el sonido: $e')),
        );
      }
    }
  }

  Color _typeColor(String type) {
    const colors = {
      'fire': Color(0xFFFF5722),
      'water': Color(0xFF2196F3),
      'grass': Color(0xFF4CAF50),
      'electric': Color(0xFFFFEB3B),
      'psychic': Color(0xFFE91E63),
      'ice': Color(0xFF00BCD4),
      'dragon': Color(0xFF673AB7),
      'dark': Color(0xFF424242),
      'fairy': Color(0xFFFF80AB),
      'normal': Color(0xFF9E9E9E),
      'fighting': Color(0xFFBF360C),
      'flying': Color(0xFF81D4FA),
      'poison': Color(0xFF9C27B0),
      'ground': Color(0xFFBCAAA4),
      'rock': Color(0xFF78909C),
      'bug': Color(0xFF8BC34A),
      'ghost': Color(0xFF512DA8),
      'steel': Color(0xFF90A4AE),
    };
    return colors[type] ?? const Color(0xFF9E9E9E);
  }

  @override
  Widget build(BuildContext context) {
    final types = (_pokemon?['types'] as List?)
            ?.map((t) => t['type']['name'].toString())
            .toList() ??
        [];
    final mainColor = types.isNotEmpty
        ? _typeColor(types.first)
        : const Color(0xFF6C63FF);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('Pokédex'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: mainColor.withValues(alpha: 0.3)),
              ),
              child: TextField(
                controller: _ctrl,
                style: GoogleFonts.poppins(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Nombre del Pokémon (ej: pikachu)',
                  hintStyle:
                      GoogleFonts.poppins(color: Colors.white38),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 16),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.search, color: mainColor),
                    onPressed: _fetchPokemon,
                  ),
                ),
                onSubmitted: (_) => _fetchPokemon(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _fetchPokemon,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFA709A),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : Text(
                        '¡Atrapar!',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 16),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            if (_error != null)
              _ErrorCard(message: _error!)
            else if (_pokemon != null)
              _PokemonCard(
                pokemon: _pokemon!,
                mainColor: mainColor,
                types: types,
                typeColor: _typeColor,
                onPlayCry: _playCry,
                isPlaying: _playing,
              )
            else
              _EmptyPokemon(),
          ],
        ),
      ),
    );
  }
}

class _PokemonCard extends StatelessWidget {
  final Map<String, dynamic> pokemon;
  final Color mainColor;
  final List<String> types;
  final Color Function(String) typeColor;
  final VoidCallback onPlayCry;
  final bool isPlaying;

  const _PokemonCard({
    required this.pokemon,
    required this.mainColor,
    required this.types,
    required this.typeColor,
    required this.onPlayCry,
    required this.isPlaying,
  });

  @override
  Widget build(BuildContext context) {
    final id = pokemon['id'];
    final name = (pokemon['name'] ?? '').toString().toUpperCase();
    final baseExp = pokemon['base_experience'] ?? 0;
    final height = (pokemon['height'] ?? 0) / 10.0;
    final weight = (pokemon['weight'] ?? 0) / 10.0;

    final imageUrl = pokemon['sprites']?['other']?['official-artwork']
            ?['front_default'] ??
        pokemon['sprites']?['front_default'];

    final abilities = (pokemon['abilities'] as List?)
            ?.map((a) => a['ability']['name'].toString())
            .toList() ??
        [];

    final stats = (pokemon['stats'] as List?)
            ?.map((s) => {
                  'name': _statName(s['stat']['name'].toString()),
                  'value': s['base_stat'],
                })
            .toList() ??
        [];

    return Column(
      children: [
        // Main card
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                mainColor.withValues(alpha: 0.3),
                mainColor.withValues(alpha: 0.05)
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
                color: mainColor.withValues(alpha: 0.4), width: 1.5),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '#${id.toString().padLeft(3, '0')}',
                          style: GoogleFonts.poppins(
                            color: Colors.white38,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // Play cry button
                        GestureDetector(
                          onTap: onPlayCry,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: mainColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: mainColor.withValues(alpha: 0.4)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isPlaying
                                      ? Icons.stop_circle
                                      : Icons.volume_up,
                                  color: mainColor,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isPlaying ? 'Detener' : '🔊 Sonido',
                                  style: GoogleFonts.poppins(
                                    color: mainColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (imageUrl != null)
                      CachedNetworkImage(
                        imageUrl: imageUrl,
                        height: 200,
                        placeholder: (_, __) => const SizedBox(
                          height: 200,
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (_, __, ___) => const Icon(
                          Icons.catching_pokemon,
                          size: 100,
                          color: Colors.white38,
                        ),
                      ),
                    Text(
                      name,
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: types
                          .map((t) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 6),
                                decoration: BoxDecoration(
                                  color:
                                      typeColor(t).withValues(alpha: 0.25),
                                  borderRadius:
                                      BorderRadius.circular(20),
                                  border: Border.all(
                                      color: typeColor(t)
                                          .withValues(alpha: 0.5)),
                                ),
                                child: Text(
                                  t.toUpperCase(),
                                  style: GoogleFonts.poppins(
                                    color: typeColor(t),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Info grid
        Row(
          children: [
            Expanded(
                child: _InfoTile(
                    label: 'Exp. Base',
                    value: '$baseExp',
                    icon: Icons.star,
                    color: const Color(0xFFFFEB3B))),
            const SizedBox(width: 10),
            Expanded(
                child: _InfoTile(
                    label: 'Altura',
                    value: '${height}m',
                    icon: Icons.height,
                    color: const Color(0xFF4FACFE))),
            const SizedBox(width: 10),
            Expanded(
                child: _InfoTile(
                    label: 'Peso',
                    value: '${weight}kg',
                    icon: Icons.fitness_center,
                    color: const Color(0xFF43E97B))),
          ],
        ),
        const SizedBox(height: 16),
        // Abilities
        _SectionCard(
          title: 'Habilidades',
          icon: Icons.auto_awesome,
          color: const Color(0xFFFA709A),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: abilities
                .map((a) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFA709A).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color:
                                const Color(0xFFFA709A).withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        a.replaceAll('-', ' ').toUpperCase(),
                        style: GoogleFonts.poppins(
                          color: const Color(0xFFFA709A),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        // Stats
        _SectionCard(
          title: 'Estadísticas Base',
          icon: Icons.bar_chart,
          color: mainColor,
          child: Column(
            children: stats
                .map((s) => _StatBar(
                      name: s['name'].toString(),
                      value: (s['value'] as int),
                      color: mainColor,
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }

  String _statName(String raw) {
    const map = {
      'hp': 'HP',
      'attack': 'Ataque',
      'defense': 'Defensa',
      'special-attack': 'Sp. Ataque',
      'special-defense': 'Sp. Defensa',
      'speed': 'Velocidad',
    };
    return map[raw] ?? raw;
  }
}

class _StatBar extends StatelessWidget {
  final String name;
  final int value;
  final Color color;
  const _StatBar(
      {required this.name, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              name,
              style: GoogleFonts.poppins(
                  color: Colors.white60, fontSize: 12),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              '$value',
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value / 255.0,
                minHeight: 8,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _InfoTile(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            label,
            style:
                GoogleFonts.poppins(color: Colors.white60, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;
  const _SectionCard(
      {required this.title,
      required this.icon,
      required this.color,
      required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _EmptyPokemon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('⚪', style: TextStyle(fontSize: 80)),
        const SizedBox(height: 16),
        Text(
          'Ingresa el nombre de un Pokémon',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(color: Colors.white38, fontSize: 15),
        ),
      ],
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Text('❌', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message,
                style: GoogleFonts.poppins(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
