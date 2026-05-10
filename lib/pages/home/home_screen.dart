import 'package:flutter/material.dart';
import '../../theme/matrix_theme.dart';
import '../../widgets/matrix_background.dart';
import '../../widgets/drum_kit.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _glitchController;
  bool _showGlitch = false;

  @override
  void initState() {
    super.initState();
    _glitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );

    // Glitch effect periodically
    Future.delayed(const Duration(seconds: 2), _triggerGlitch);
  }

  void _triggerGlitch() {
    if (!mounted) return;

    setState(() => _showGlitch = true);
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() => _showGlitch = false);
        Future.delayed(
          Duration(seconds: 3 + DateTime.now().second % 5),
          _triggerGlitch,
        );
      }
    });
  }

  @override
  void dispose() {
    _glitchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MatrixBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Logo com efeito glitch
                _buildGlitchTitle(),
                const SizedBox(height: 10),
                Text(
                  'Desenvolvedor Full Stack & Baterista',
                  style: TextStyle(
                    fontFamily: 'ShareTechMono',
                    color: MatrixTheme.secondaryGreen,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // Drum Kit
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: MatrixTheme.glowBox,
                  child: Column(
                    children: [
                      Text(
                        '🥁 BATERIA INTERATIVA',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          color: MatrixTheme.primaryGreen,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const DrumKit(),
                      const SizedBox(height: 10),
                      Text(
                        'Toque nos pads para tocar!',
                        style: TextStyle(
                          color: MatrixTheme.secondaryGreen.withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Cards de navegação
                _buildNavCards(),
                const SizedBox(height: 30),

                // CTA
                ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/feed'),
                  icon: const Icon(Icons.code),
                  label: const Text('EXPLORAR PROJETOS'),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlitchTitle() {
    return Stack(
      children: [
        if (_showGlitch) ...[
          Transform.translate(
            offset: const Offset(-3, 0),
            child: Text(
              'BateraDev',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: MatrixTheme.accentPurple.withOpacity(0.7),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(3, 0),
            child: Text(
              'BateraDev',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: MatrixTheme.primaryGreen.withOpacity(0.7),
              ),
            ),
          ),
        ],
        Text(
          'BateraDev',
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 36,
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

  Widget _buildNavCards() {
    final items = [
      {
        'icon': Icons.rss_feed,
        'title': 'Feed',
        'subtitle': 'Posts e atualizações',
        'route': '/feed',
      },
      {
        'icon': Icons.person,
        'title': 'Perfil',
        'subtitle': 'Minha conta',
        'route': '/profile',
      },
      {
        'icon': Icons.code,
        'title': 'Projetos',
        'subtitle': 'GitHub Portfolio',
        'route': '/dashboard',
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildNavCard(
          icon: item['icon'] as IconData,
          title: item['title'] as String,
          subtitle: item['subtitle'] as String,
          onTap: () => Navigator.pushNamed(context, item['route'] as String),
        );
      },
    );
  }

  Widget _buildNavCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: MatrixTheme.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: MatrixTheme.cardBorder, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: MatrixTheme.primaryGreen),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Orbitron',
                color: MatrixTheme.primaryGreen,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: MatrixTheme.secondaryGreen.withOpacity(0.7),
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
