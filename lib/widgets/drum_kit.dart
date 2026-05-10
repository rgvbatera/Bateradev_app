import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/matrix_theme.dart';

class DrumKit extends StatefulWidget {
  const DrumKit({super.key});

  @override
  State<DrumKit> createState() => _DrumKitState();
}

class _DrumKitState extends State<DrumKit> {
  final Map<String, bool> _activeKeys = {};

  void _playDrum(String drum) {
    // Haptic feedback
    HapticFeedback.mediumImpact();

    setState(() {
      _activeKeys[drum] = true;
    });

    // Visual feedback duration
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() {
          _activeKeys[drum] = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Linha superior: Pratos
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildDrumPad('hihat', '🎛️', 'Hi-Hat', 50),
            _buildDrumPad('crash', '💥', 'Crash', 55),
            _buildDrumPad('ride', '🔔', 'Ride', 55),
          ],
        ),
        const SizedBox(height: 12),
        // Linha do meio: Tons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildDrumPad('tom1', '🥁', 'Tom 1', 52),
            _buildDrumPad('tom2', '🥁', 'Tom 2', 52),
          ],
        ),
        const SizedBox(height: 12),
        // Linha inferior: Caixa, Surdo e Bumbo
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildDrumPad('snare', '🪘', 'Caixa', 55),
            _buildDrumPad('floortom', '🥁', 'Surdo', 55),
            _buildDrumPad('kick', '⚫', 'Bumbo', 60),
          ],
        ),
      ],
    );
  }

  Widget _buildDrumPad(String id, String emoji, String label, double size) {
    final isActive = _activeKeys[id] ?? false;

    return GestureDetector(
      onTapDown: (_) => _playDrum(id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive
              ? MatrixTheme.primaryGreen.withOpacity(0.3)
              : MatrixTheme.cardBackground,
          border: Border.all(
            color: isActive ? MatrixTheme.primaryGreen : MatrixTheme.cardBorder,
            width: isActive ? 3 : 2,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: MatrixTheme.primaryGreen.withOpacity(0.5),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: TextStyle(fontSize: size * 0.35)),
            Text(
              label,
              style: TextStyle(
                color: isActive
                    ? MatrixTheme.primaryGreen
                    : MatrixTheme.secondaryGreen,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
