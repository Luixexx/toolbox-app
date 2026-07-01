import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class GenderScreen extends StatefulWidget {
  const GenderScreen({super.key});

  @override
  State<GenderScreen> createState() => _GenderScreenState();
}

class _GenderScreenState extends State<GenderScreen>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  bool _loading = false;
  Map<String, dynamic>? _result;
  String? _error;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _predict() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;

    setState(() {
      _loading = true;
      _result = null;
      _error = null;
    });
    _animCtrl.reset();

    try {
      final res = await http.get(
          Uri.parse('https://api.genderize.io/?name=${Uri.encodeComponent(name)}'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _result = data;
          _loading = false;
        });
        _animCtrl.forward();
      } else {
        setState(() {
          _error = 'Error al consultar la API';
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

  bool get _isMale => _result?['gender'] == 'male';

  @override
  Widget build(BuildContext context) {
    final bgColor = _result == null
        ? const Color(0xFF0F0F1A)
        : _isMale
            ? const Color(0xFF0A1628)
            : const Color(0xFF1A0A14);

    final accentColor = _result == null
        ? const Color(0xFF6C63FF)
        : _isMale
            ? const Color(0xFF4FACFE)
            : const Color(0xFFFF6584);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      color: bgColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Text('Predictor de Género'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Search field
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accentColor.withValues(alpha: 0.3)),
                ),
                child: TextField(
                  controller: _controller,
                  style: GoogleFonts.poppins(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Ingresa un nombre...',
                    hintStyle: GoogleFonts.poppins(color: Colors.white38),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    suffixIcon: IconButton(
                      icon: Icon(Icons.search, color: accentColor),
                      onPressed: _predict,
                    ),
                  ),
                  onSubmitted: (_) => _predict(),
                  textCapitalization: TextCapitalization.words,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _predict,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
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
                          'Predecir Género',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white),
                        ),
                ),
              ),
              const SizedBox(height: 32),
              if (_error != null)
                _ErrorCard(message: _error!)
              else if (_result != null)
                FadeTransition(
                  opacity: _fadeAnim,
                  child: _GenderResultCard(result: _result!),
                )
              else
                _PlaceholderHint(accentColor: accentColor),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderResultCard extends StatelessWidget {
  final Map<String, dynamic> result;
  const _GenderResultCard({required this.result});

  bool get isMale => result['gender'] == 'male';
  double get prob => (result['probability'] ?? 0.0).toDouble();

  @override
  Widget build(BuildContext context) {
    final color = isMale ? const Color(0xFF4FACFE) : const Color(0xFFFF6584);
    final emoji = isMale ? '👨' : '👩';
    final label = isMale ? 'Masculino' : 'Femenino';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 80)),
          const SizedBox(height: 12),
          Text(
            result['name']?.toString().toUpperCase() ?? '',
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 20),
          _ProbabilityBar(probability: prob, color: color),
          const SizedBox(height: 8),
          Text(
            'Probabilidad: ${(prob * 100).toStringAsFixed(1)}%',
            style: GoogleFonts.poppins(
              color: Colors.white60,
              fontSize: 13,
            ),
          ),
          if (result['count'] != null) ...[
            const SizedBox(height: 4),
            Text(
              'Basado en ${result['count']} registros',
              style: GoogleFonts.poppins(color: Colors.white38, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProbabilityBar extends StatelessWidget {
  final double probability;
  final Color color;
  const _ProbabilityBar({required this.probability, required this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(
        value: probability,
        minHeight: 10,
        backgroundColor: Colors.white12,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

class _PlaceholderHint extends StatelessWidget {
  final Color accentColor;
  const _PlaceholderHint({required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(Icons.person_search, size: 80, color: accentColor.withValues(alpha: 0.4)),
        const SizedBox(height: 16),
        Text(
          'Ingresa un nombre para predecir el género',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: Colors.white38,
            fontSize: 15,
          ),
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
          const Icon(Icons.error_outline, color: Colors.red),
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
