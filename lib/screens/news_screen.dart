import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _posts = [];
  String? _error;

  // WordPress site - using a public tech/DR WordPress blog
  // You must post which API you use in the forum
  static const String _siteUrl = 'https://wptavern.com';
  static const String _apiUrl = 'https://wptavern.com/wp-json/wp/v2';

  @override
  void initState() {
    super.initState();
    _fetchNews();
  }

  Future<void> _fetchNews() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Fetch latest 3 posts
      final postsRes = await http.get(
          Uri.parse('$_apiUrl/posts?per_page=3&_embed=true'));

      if (postsRes.statusCode == 200) {
        final posts =
            List<Map<String, dynamic>>.from(jsonDecode(postsRes.body));
        setState(() {
          _posts = posts;
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Error ${postsRes.statusCode}';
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

  String _stripHtml(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#8217;', "'")
        .replaceAll('&#8216;', "'")
        .replaceAll('&#8220;', '"')
        .replaceAll('&#8221;', '"')
        .trim();
  }

  String _getExcerpt(Map<String, dynamic> post) {
    final excerpt = post['excerpt']?['rendered'] ?? '';
    final stripped = _stripHtml(excerpt);
    if (stripped.length > 200) return '${stripped.substring(0, 200)}...';
    return stripped;
  }

  String? _getFeaturedImage(Map<String, dynamic> post) {
    try {
      final embedded = post['_embedded'];
      if (embedded == null) return null;
      final media = embedded['wp:featuredmedia'];
      if (media == null || media.isEmpty) return null;
      return media[0]['source_url'] as String?;
    } catch (_) {
      return null;
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      const months = [
        'Ene','Feb','Mar','Abr','May','Jun',
        'Jul','Ago','Sep','Oct','Nov','Dic'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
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
        title: const Text('Noticias WordPress'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchNews,
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                  color: Color(0xFF30CFD0)))
          : _error != null
              ? _ErrorView(message: _error!, onRetry: _fetchNews)
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      // Site header
                      _SiteHeader(siteUrl: _siteUrl, onOpen: _openUrl),
                      // Posts
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.article,
                                    color: Color(0xFF30CFD0), size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Últimas 3 noticias',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'API: $_apiUrl/posts',
                              style: GoogleFonts.poppins(
                                  color: Colors.white38, fontSize: 11),
                            ),
                            const SizedBox(height: 16),
                            ..._posts.map((post) => _NewsCard(
                                  post: post,
                                  getExcerpt: _getExcerpt,
                                  getFeaturedImage: _getFeaturedImage,
                                  formatDate: _formatDate,
                                  stripHtml: _stripHtml,
                                  onOpenUrl: _openUrl,
                                )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _SiteHeader extends StatelessWidget {
  final String siteUrl;
  final Future<void> Function(String) onOpen;
  const _SiteHeader({required this.siteUrl, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF30CFD0), Color(0xFF667EEA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          // WordPress logo
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Center(
              child: CachedNetworkImage(
                imageUrl: '$siteUrl/favicon.ico',
                width: 48,
                height: 48,
                placeholder: (_, __) =>
                    const Icon(Icons.language, size: 40, color: Color(0xFF21759B)),
                errorWidget: (_, __, ___) =>
                    const Icon(Icons.language, size: 40, color: Color(0xFF21759B)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'WP Tavern',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            siteUrl,
            style: GoogleFonts.poppins(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => onOpen(siteUrl),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white38),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.open_in_browser,
                      color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Visitar sitio',
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13),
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

class _NewsCard extends StatelessWidget {
  final Map<String, dynamic> post;
  final String Function(Map<String, dynamic>) getExcerpt;
  final String? Function(Map<String, dynamic>) getFeaturedImage;
  final String Function(String) formatDate;
  final String Function(String) stripHtml;
  final Future<void> Function(String) onOpenUrl;

  const _NewsCard({
    required this.post,
    required this.getExcerpt,
    required this.getFeaturedImage,
    required this.formatDate,
    required this.stripHtml,
    required this.onOpenUrl,
  });

  @override
  Widget build(BuildContext context) {
    final title = stripHtml(post['title']?['rendered'] ?? 'Sin título');
    final excerpt = getExcerpt(post);
    final date = formatDate(post['date'] ?? '');
    final link = post['link'] ?? '';
    final featuredImg = getFeaturedImage(post);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: const Color(0xFF30CFD0).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (featuredImg != null)
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              child: CachedNetworkImage(
                imageUrl: featuredImg,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  height: 180,
                  color: const Color(0xFF30CFD0).withValues(alpha: 0.1),
                  child: const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF30CFD0)),
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  height: 100,
                  color: const Color(0xFF30CFD0).withValues(alpha: 0.1),
                  child: const Icon(Icons.image_not_supported,
                      color: Colors.white38),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 12, color: Color(0xFF30CFD0)),
                    const SizedBox(width: 4),
                    Text(
                      date,
                      style: GoogleFonts.poppins(
                          color: const Color(0xFF30CFD0),
                          fontSize: 11,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  excerpt,
                  style: GoogleFonts.poppins(
                    color: Colors.white60,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => onOpenUrl(link),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF30CFD0), Color(0xFF667EEA)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.open_in_new,
                            color: Colors.white, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Visitar noticia completa',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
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
            const Icon(Icons.newspaper, size: 64, color: Colors.white24),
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
                  backgroundColor: const Color(0xFF30CFD0)),
            ),
          ],
        ),
      ),
    );
  }
}
