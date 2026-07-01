import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class AgeScreen extends StatefulWidget {
  const AgeScreen({super.key});

  @override
  State<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends State<AgeScreen>
    with SingleTickerProviderStateMixin {
  final _ctrl = TextEditingController();
  bool _loading = false;
  Map<String, dynamic>? _result;
  String? _error;
  late AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _predict() async {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _loading = true;
      _result = null;
      _error = null;
    });
    _animCtrl.reset();
    try {
      final res = await http.get(
          Uri.parse('https://api.agify.io/?name=${Uri.encodeComponent(name)}'));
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

  _AgeCategory _getCategory(int age) {
    if (age < 30) return _AgeCategory.young;
    if (age < 60) return _AgeCategory.adult;
    return _AgeCategory.elder;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('Predictor de Edad'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.3)),
              ),
              child: TextField(
                controller: _ctrl,
                style: GoogleFonts.poppins(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Ingresa un nombre...',
                  hintStyle: GoogleFonts.poppins(color: Colors.white38),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 16),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search,
                        color: Color(0xFF6C63FF)),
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
                  backgroundColor: const Color(0xFF6C63FF),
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
                        'Predecir Edad',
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
                opacity: CurvedAnimation(
                    parent: _animCtrl, curve: Curves.easeInOut),
                child: _AgeResultCard(
                  result: _result!,
                  category: _getCategory((_result!['age'] ?? 0) as int),
                ),
              )
            else
              _PlaceholderHint(),
          ],
        ),
      ),
    );
  }
}

enum _AgeCategory { young, adult, elder }

class _AgeResultCard extends StatelessWidget {
  final Map<String, dynamic> result;
  final _AgeCategory category;
  const _AgeResultCard(
      {required this.result, required this.category});

  String get _emoji {
    switch (category) {
      case _AgeCategory.young:
        return '🧑';
      case _AgeCategory.adult:
        return '🧔';
      case _AgeCategory.elder:
        return '👴';
    }
  }

  String get _label {
    switch (category) {
      case _AgeCategory.young:
        return 'Joven';
      case _AgeCategory.adult:
        return 'Adulto';
      case _AgeCategory.elder:
        return 'Anciano';
    }
  }

  String get _message {
    switch (category) {
      case _AgeCategory.young:
        return 'Con toda la energía del mundo. ¡La vida apenas comienza!';
      case _AgeCategory.adult:
        return 'En la plenitud de la vida, con experiencia y vitalidad.';
      case _AgeCategory.elder:
        return 'Lleno de sabiduría y experiencias invaluables.';
    }
  }

  Color get _color {
    switch (category) {
      case _AgeCategory.young:
        return const Color(0xFF43E97B);
      case _AgeCategory.adult:
        return const Color(0xFF4FACFE);
      case _AgeCategory.elder:
        return const Color(0xFFFA709A);
    }
  }

  @override
  Widget build(BuildContext context) {
    final age = (result['age'] ?? 0) as int;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_color.withValues(alpha: 0.2), _color.withValues(alpha: 0.03)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _color.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        children: [
          Text(_emoji, style: const TextStyle(fontSize: 80)),
          const SizedBox(height: 12),
          Text(
            result['name']?.toString().toUpperCase() ?? '',
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$age',
                style: GoogleFonts.poppins(
                  fontSize: 72,
                  fontWeight: FontWeight.w900,
                  color: _color,
                  height: 1,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12, left: 4),
                child: Text(
                  'años',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              color: _color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Text(
              _label,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _color,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white60,
              fontSize: 14,
            ),
          ),
          if (result['count'] != null) ...[
            const SizedBox(height: 8),
            Text(
              'Basado en ${result['count']} registros',
              style: GoogleFonts.poppins(
                  color: Colors.white38, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlaceholderHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('🎂', style: TextStyle(fontSize: 80)),
        const SizedBox(height: 16),
        Text(
          'Ingresa un nombre para estimar la edad',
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
