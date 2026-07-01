import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class UniversitiesScreen extends StatefulWidget {
  const UniversitiesScreen({super.key});

  @override
  State<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends State<UniversitiesScreen> {
  final _ctrl = TextEditingController(text: 'Dominican Republic');
  bool _loading = false;
  List<Map<String, dynamic>> _universities = [];
  String? _error;
  String _searchedCountry = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final country = _ctrl.text.trim();
    if (country.isEmpty) return;
    setState(() {
      _loading = true;
      _universities = [];
      _error = null;
      _searchedCountry = country;
    });
    try {
      final url = 'https://adamix.net/proxy.php?country=${Uri.encodeComponent(country)}';
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) {
          setState(() {
            _universities = List<Map<String, dynamic>>.from(data);
            _loading = false;
          });
        } else {
          setState(() {
            _error = 'Respuesta inesperada de la API';
            _loading = false;
          });
        }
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

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url.startsWith('http') ? url : 'https://$url');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('Universidades por País'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: const Color(0xFF43E97B).withValues(alpha: 0.3)),
                  ),
                  child: TextField(
                    controller: _ctrl,
                    style: GoogleFonts.poppins(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'País en inglés (ej: Dominican Republic)',
                      hintStyle: GoogleFonts.poppins(color: Colors.white38),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      prefixIcon: const Icon(Icons.flag,
                          color: Color(0xFF43E97B)),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _search,
                    icon: _loading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.search, color: Colors.white),
                    label: Text(
                      'Buscar Universidades',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF43E97B),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_universities.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.school,
                      color: Color(0xFF43E97B), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '${_universities.length} universidades en $_searchedCountry',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF43E97B),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF43E97B)))
                : _error != null
                    ? _ErrorWidget(message: _error!)
                    : _universities.isEmpty
                        ? _EmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            itemCount: _universities.length,
                            itemBuilder: (ctx, i) => _UniCard(
                              uni: _universities[i],
                              index: i,
                              onOpenUrl: _openUrl,
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _UniCard extends StatelessWidget {
  final Map<String, dynamic> uni;
  final int index;
  final Future<void> Function(String) onOpenUrl;

  const _UniCard(
      {required this.uni,
      required this.index,
      required this.onOpenUrl});

  @override
  Widget build(BuildContext context) {
    final name = uni['name'] ?? uni['alpha_two_code'] ?? 'Universidad';
    final domains = (uni['domains'] as List?)?.cast<String>() ?? [];
    final webPages = (uni['web_pages'] as List?)?.cast<String>() ?? [];
    final country = uni['country'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: const Color(0xFF43E97B).withValues(alpha: 0.15)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF43E97B).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF43E97B),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name.toString(),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            if (domains.isNotEmpty) ...[
              const SizedBox(height: 10),
              _InfoRow(
                  icon: Icons.language,
                  label: 'Dominio',
                  value: domains.first),
            ],
            if (country.isNotEmpty) ...[
              const SizedBox(height: 4),
              _InfoRow(
                  icon: Icons.flag,
                  label: 'País',
                  value: country.toString()),
            ],
            if (webPages.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: webPages.take(2).map((url) {
                  return GestureDetector(
                    onTap: () => onOpenUrl(url),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF43E97B).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFF43E97B).withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.open_in_new,
                              size: 14, color: Color(0xFF43E97B)),
                          const SizedBox(width: 4),
                          Text(
                            'Visitar sitio web',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF43E97B),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.white38),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: GoogleFonts.poppins(
              color: Colors.white38, fontSize: 12),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
                color: Colors.white60, fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.school_outlined,
              size: 64, color: Colors.white24),
          const SizedBox(height: 16),
          Text(
            'Busca universidades por país',
            style: GoogleFonts.poppins(
                color: Colors.white38, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  final String message;
  const _ErrorWidget({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}
