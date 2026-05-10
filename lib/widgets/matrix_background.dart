import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/matrix_theme.dart';

class MatrixBackground extends StatefulWidget {
  final Widget child;

  const MatrixBackground({super.key, required this.child});

  @override
  State<MatrixBackground> createState() => _MatrixBackgroundState();
}

class _MatrixBackgroundState extends State<MatrixBackground> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: MatrixRain()),
        widget.child,
      ],
    );
  }
}

class MatrixRain extends StatefulWidget {
  const MatrixRain({super.key});

  @override
  State<MatrixRain> createState() => _MatrixRainState();
}

class _MatrixRainState extends State<MatrixRain> {
  late List<MatrixColumn> columns;
  late Timer timer;
  final Random random = Random();

  static const String chars =
      'アイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワヲン0123456789ABCDEF<>{}[]';

  @override
  void initState() {
    super.initState();
    columns = [];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initColumns();
      timer = Timer.periodic(const Duration(milliseconds: 80), (_) {
        if (mounted) {
          setState(() {
            _updateColumns();
          });
        }
      });
    });
  }

  void _initColumns() {
    final width = MediaQuery.of(context).size.width;
    final columnCount = (width / 20).floor();

    columns = List.generate(columnCount, (index) {
      return MatrixColumn(
        x: index * 20.0,
        y: random.nextDouble() * -500,
        speed: 2 + random.nextDouble() * 3,
        chars: _generateChars(),
      );
    });
  }

  List<String> _generateChars() {
    final length = 10 + random.nextInt(20);
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]);
  }

  void _updateColumns() {
    final height = MediaQuery.of(context).size.height;

    for (var column in columns) {
      column.y += column.speed;

      if (column.y > height + 200) {
        column.y = random.nextDouble() * -300;
        column.chars = _generateChars();
        column.speed = 2 + random.nextDouble() * 3;
      }

      // Randomly change some characters
      if (random.nextDouble() > 0.95) {
        final index = random.nextInt(column.chars.length);
        column.chars[index] = chars[random.nextInt(chars.length)];
      }
    }
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: MatrixTheme.background,
      child: CustomPaint(painter: MatrixPainter(columns), size: Size.infinite),
    );
  }
}

class MatrixColumn {
  double x;
  double y;
  double speed;
  List<String> chars;

  MatrixColumn({
    required this.x,
    required this.y,
    required this.speed,
    required this.chars,
  });
}

class MatrixPainter extends CustomPainter {
  final List<MatrixColumn> columns;

  MatrixPainter(this.columns);

  @override
  void paint(Canvas canvas, Size size) {
    for (var column in columns) {
      for (var i = 0; i < column.chars.length; i++) {
        final y = column.y + (i * 18);

        if (y < 0 || y > size.height) continue;

        // First character is brighter
        final opacity = i == 0 ? 1.0 : max(0.1, 1 - (i / column.chars.length));
        final color = i == 0
            ? MatrixTheme.primaryGreen
            : MatrixTheme.primaryGreen.withOpacity(opacity * 0.7);

        final textPainter = TextPainter(
          text: TextSpan(
            text: column.chars[i],
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontFamily: 'monospace',
              shadows: i == 0
                  ? [
                      Shadow(
                        color: MatrixTheme.primaryGreen.withOpacity(0.8),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
          ),
          textDirection: TextDirection.ltr,
        );

        textPainter.layout();
        textPainter.paint(canvas, Offset(column.x, y));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
