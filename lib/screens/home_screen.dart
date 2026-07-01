import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../main.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tools = [
      _ToolItem(Icons.person, 'Predictor de Género',
          'Adivina el género por nombre', 1),
      _ToolItem(
          Icons.cake, 'Predictor de Edad', 'Estima la edad por nombre', 2),
      _ToolItem(Icons.school, 'Universidades', 'Universidades por país', 3),
      _ToolItem(Icons.cloud, 'Clima RD', 'Pronóstico del tiempo', 4),
      _ToolItem(
          Icons.catching_pokemon, 'Pokédex', 'Info de tu Pokémon favorito', 5),
      _ToolItem(Icons.newspaper, 'Noticias WordPress',
          'Últimas noticias del blog', 6),
      _ToolItem(Icons.info, 'Acerca de', 'Información del desarrollador', 7),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: const Color(0xFF1A1A2E),
            flexibleSpace: FlexibleSpaceBar(
              title: Text('Toolbox App',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, fontSize: 22)),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    'https://images.unsplash.com/photo-1530124566582-a618bc2615dc?w=800',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1A1A2E), Color(0xFF6C63FF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Icon(Icons.build_circle,
                          size: 100, color: Colors.white54),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          const Color(0xFF0F0F1A).withValues(alpha: 0.9)
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('¡Bienvenido!',
                      style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  Text('Selecciona una herramienta para comenzar.',
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: Colors.white60)),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _ToolCard(tool: tools[index]),
                childCount: tools.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }
}

class _ToolItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final int tabIndex;
  _ToolItem(this.icon, this.title, this.subtitle, this.tabIndex);
}

class _ToolCard extends StatelessWidget {
  final _ToolItem tool;
  const _ToolCard({required this.tool});

  static const List<List<Color>> _gradients = [
    [Color(0xFF6C63FF), Color(0xFF3F3D56)],
    [Color(0xFFFF6584), Color(0xFFFF8E53)],
    [Color(0xFF43E97B), Color(0xFF38F9D7)],
    [Color(0xFF4FACFE), Color(0xFF00F2FE)],
    [Color(0xFFFA709A), Color(0xFFFEE140)],
    [Color(0xFF30CFD0), Color(0xFF667EEA)],
    [Color(0xFFA18CD1), Color(0xFFFBC2EB)],
  ];

  @override
  Widget build(BuildContext context) {
    final grad = _gradients[(tool.tabIndex - 1) % _gradients.length];
    return GestureDetector(
      onTap: () => MainNavigator.goToTab(tool.tabIndex),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: grad,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: grad[0].withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(tool.icon, size: 36, color: Colors.white),
              const Spacer(),
              Text(tool.title,
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              Text(tool.subtitle,
                  style:
                      GoogleFonts.poppins(fontSize: 10, color: Colors.white70),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
