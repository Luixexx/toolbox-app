import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      debugPrint('No se pudo abrir: $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
          backgroundColor: const Color(0xFF1A1A2E),
          title: const Text('Acerca de')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1A1A2E), Color(0xFF6C63FF)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: const Color(0xFF6C63FF), width: 3),
                      boxShadow: [
                        BoxShadow(
                            color:
                                const Color(0xFF6C63FF).withValues(alpha: 0.4),
                            blurRadius: 20,
                            spreadRadius: 2)
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset('assets/images/foto.jpg',
                          fit: BoxFit.cover, errorBuilder: (_, error, __) {
                        debugPrint('Error cargando foto: $error');
                        return Container(
                          color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                          child: const Icon(Icons.person,
                              size: 60, color: Colors.white),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Luis Elian Perez',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold)),
                  Text('Desarrollador Mobile',
                      style: GoogleFonts.poppins(
                          color: const Color(0xFF6C63FF),
                          fontSize: 16,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text('ITLA • Desarrollo de Aplicaciones Móviles',
                      style: GoogleFonts.poppins(
                          color: Colors.white54, fontSize: 13)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle('Acerca de mí'),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16)),
                    child: Text(
                      'Estudiante de Desarrollo de Aplicaciones Móviles en ITLA. '
                      'Apasionado por el desarrollo móvil con Flutter. '
                      'Actualmente trabajando en TUI Musement.',
                      style: GoogleFonts.poppins(
                          color: Colors.white70, fontSize: 14, height: 1.6),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle('Contacto'),
                  const SizedBox(height: 12),
                  _ContactCard(
                      icon: Icons.code,
                      label: 'GitHub',
                      value: 'github.com/Luixexx',
                      color: const Color(0xFF6C63FF),
                      onTap: () => _openUrl('https://github.com/Luixexx')),
                  const SizedBox(height: 10),
                  _ContactCard(
                      icon: Icons.school,
                      label: 'Institución',
                      value: 'ITLA',
                      color: const Color(0xFF43E97B),
                      onTap: () => _openUrl('https://www.itla.edu.do')),
                  const SizedBox(height: 10),
                  const _ContactCard(
                      icon: Icons.location_on,
                      label: 'Ubicación',
                      value: 'República Dominicana',
                      color: Color(0xFF4FACFE),
                      onTap: null),
                  const SizedBox(height: 10),
                  const _SectionTitle('Tecnologías'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'Flutter',
                      'Dart',
                      'REST APIs',
                      'Git',
                      'Android',
                      'iOS',
                      'Material Design'
                    ]
                        .map((t) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6C63FF)
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: const Color(0xFF6C63FF)
                                        .withValues(alpha: 0.3)),
                              ),
                              child: Text(t,
                                  style: GoogleFonts.poppins(
                                      color: const Color(0xFF6C63FF),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500)),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 32),
                  Center(
                      child: Column(children: [
                    Text('Toolbox App v1.0.0',
                        style: GoogleFonts.poppins(
                            color: Colors.white38, fontSize: 12)),
                    Text('Tarea 6 · ITLA 2025',
                        style: GoogleFonts.poppins(
                            color: Colors.white38, fontSize: 12)),
                    const SizedBox(height: 8),
                    Text('🇩🇴 Hecho con ❤️ en RD',
                        style: GoogleFonts.poppins(
                            color: Colors.white54, fontSize: 13)),
                  ])),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.poppins(
          color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold));
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  final VoidCallback? onTap;
  const _ContactCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.poppins(
                        color: Colors.white54, fontSize: 12)),
                Text(value,
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 14)),
              ],
            )),
            if (onTap != null) Icon(Icons.open_in_new, color: color, size: 18),
          ],
        ),
      ),
    );
  }
}
