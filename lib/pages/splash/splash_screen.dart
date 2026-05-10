import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:bateradev_app/theme/matrix_theme.dart';
import 'package:bateradev_app/services/api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;

  final List<MatrixDrop> _drops = [];
  late Timer _matrixTimer;
  final Random _random = Random();

  static const String _chars = 'アイウエオカキクケコサシスセソタチツテトナニヌネノ0123456789ABCDEF';

  @override
  void initState() {
    super.initState();

    // Fade animation for logo
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    // Pulse animation for logo
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Start animations
    _fadeController.forward();

    // Matrix rain effect
    _matrixTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted) {
        setState(() {
          _updateDrops();
        });
      }
    });

    // Check auth and navigate
    _checkAuthAndNavigate();
  }

  void _updateDrops() {
    // Add new drops
    if (_drops.length < 30 && _random.nextDouble() > 0.7) {
      _drops.add(
        MatrixDrop(
          x: _random.nextDouble() * 400,
          y: -20,
          speed: 3 + _random.nextDouble() * 5,
          char: _chars[_random.nextInt(_chars.length)],
        ),
      );
    }

    // Update existing drops
    for (var drop in _drops) {
      drop.y += drop.speed;
      if (_random.nextDouble() > 0.9) {
        drop.char = _chars[_random.nextInt(_chars.length)];
      }
    }

    // Remove off-screen drops
    _drops.removeWhere((drop) => drop.y > 800);
  }

  Future<void> _checkAuthAndNavigate() async {
    // Espera animação inicial
    await Future.delayed(const Duration(milliseconds: 3500));

    if (!mounted) return;

    // Verifica se está logado
    final isLoggedIn = await ApiService.isLoggedIn();

    if (!mounted) return;

    if (isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/main');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    _matrixTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MatrixTheme.background,
      body: Stack(
        children: [
          // Matrix rain background
          CustomPaint(painter: _MatrixRainPainter(_drops), size: Size.infinite),

          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.5,
                colors: [
                  Colors.transparent,
                  MatrixTheme.background.withOpacity(0.8),
                ],
              ),
            ),
          ),

          // Content
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo animado
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: MatrixTheme.primaryGreen,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: MatrixTheme.primaryGreen.withOpacity(0.4),
                            blurRadius: 30,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'BD',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                            color: MatrixTheme.primaryGreen,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Title com glitch
                  _buildGlitchTitle(),
                  const SizedBox(height: 10),

                  // Subtitle
                  Text(
                    'Full Stack Developer & Drummer',
                    style: TextStyle(
                      fontFamily: 'ShareTechMono',
                      color: MatrixTheme.secondaryGreen.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 50),

                  // Loading indicator
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        MatrixTheme.primaryGreen.withOpacity(0.7),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Loading text
                  Text(
                    'Inicializando...',
                    style: TextStyle(
                      fontFamily: 'ShareTechMono',
                      color: MatrixTheme.accentPurple.withOpacity(0.7),
                      fontSize: 12,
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

  Widget _buildGlitchTitle() {
    return Stack(
      children: [
        // Glitch layers
        Transform.translate(
          offset: const Offset(-2, 0),
          child: Text(
            'BateraDev',
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: MatrixTheme.accentPurple.withOpacity(0.5),
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(2, 0),
          child: Text(
            'BateraDev',
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: MatrixTheme.primaryGreen.withOpacity(0.5),
            ),
          ),
        ),
        // Main text
        Text(
          'BateraDev',
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: MatrixTheme.primaryGreen,
            shadows: [
              Shadow(
                color: MatrixTheme.primaryGreen.withOpacity(0.5),
                blurRadius: 20,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class MatrixDrop {
  double x;
  double y;
  double speed;
  String char;

  MatrixDrop({
    required this.x,
    required this.y,
    required this.speed,
    required this.char,
  });
}

class _MatrixRainPainter extends CustomPainter {
  final List<MatrixDrop> drops;

  _MatrixRainPainter(this.drops);

  @override
  void paint(Canvas canvas, Size size) {
    for (var drop in drops) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: drop.char,
          style: TextStyle(
            color: MatrixTheme.primaryGreen.withOpacity(0.6),
            fontSize: 16,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(drop.x, drop.y));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
