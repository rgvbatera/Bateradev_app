import 'package:flutter/material.dart';
import '../../theme/matrix_theme.dart';
import '../../widgets/matrix_background.dart';
import '../../services/api_service.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await ApiService.getUser();
    if (mounted) {
      setState(() {
        _user = user;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MatrixBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(),
              // Content
              Expanded(child: _buildContent()),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    final username = _user?['username'] ?? 'Usuário';

    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Avatar
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/profile'),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: MatrixTheme.primaryGreen, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: MatrixTheme.primaryGreen.withOpacity(0.3),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: CircleAvatar(
                backgroundColor: MatrixTheme.cardBackground,
                child: Text(
                  username[0].toUpperCase(),
                  style: const TextStyle(
                    color: MatrixTheme.primaryGreen,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Greeting
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Olá, $username!',
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    color: MatrixTheme.primaryGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Bem-vindo ao BateraDev',
                  style: TextStyle(
                    color: MatrixTheme.secondaryGreen.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          // Logout
          IconButton(
            icon: const Icon(Icons.logout, color: MatrixTheme.accentPurple),
            onPressed: _handleLogout,
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return _buildFeedTab();
      case 2:
        return _buildProjectsTab();
      case 3:
        return _buildSocialTab();
      default:
        return _buildHomeTab();
    }
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick actions
          const Text(
            'Acesso Rápido',
            style: TextStyle(
              fontFamily: 'Orbitron',
              color: MatrixTheme.primaryGreen,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _buildQuickAction(
                icon: Icons.rss_feed,
                title: 'Feed',
                subtitle: 'Ver posts',
                onTap: () => setState(() => _currentIndex = 1),
              ),
              _buildQuickAction(
                icon: Icons.code,
                title: 'Projetos',
                subtitle: 'GitHub',
                onTap: () => setState(() => _currentIndex = 2),
              ),
              _buildQuickAction(
                icon: Icons.share,
                title: 'Redes',
                subtitle: 'Sociais',
                onTap: () => setState(() => _currentIndex = 3),
              ),
              _buildQuickAction(
                icon: Icons.person,
                title: 'Perfil',
                subtitle: 'Minha conta',
                onTap: () => Navigator.pushNamed(context, '/profile'),
              ),
            ],
          ),
          const SizedBox(height: 30),

          // Stats section
          const Text(
            'Estatísticas',
            style: TextStyle(
              fontFamily: 'Orbitron',
              color: MatrixTheme.primaryGreen,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.article,
                  value: '0',
                  label: 'Posts',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.favorite,
                  value: '0',
                  label: 'Likes',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.comment,
                  value: '0',
                  label: 'Comentários',
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),

          // About section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: MatrixTheme.glowBox,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.info_outline, color: MatrixTheme.accentPurple),
                    SizedBox(width: 8),
                    Text(
                      'Sobre o BateraDev',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        color: MatrixTheme.primaryGreen,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Desenvolvedor Full Stack apaixonado por tecnologia e bateria. '
                  'Aqui você encontra meus projetos, tutoriais e muito mais!',
                  style: TextStyle(
                    color: MatrixTheme.secondaryGreen.withOpacity(0.8),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Feed',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  color: MatrixTheme.primaryGreen,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.add_circle,
                  color: MatrixTheme.primaryGreen,
                ),
                onPressed: () => Navigator.pushNamed(context, '/feed'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.rss_feed,
                  size: 80,
                  color: MatrixTheme.primaryGreen.withOpacity(0.3),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/feed'),
                  child: const Text('Ver Feed Completo'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProjectsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Projetos',
            style: TextStyle(
              fontFamily: 'Orbitron',
              color: MatrixTheme.primaryGreen,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          _buildProjectCard(
            title: 'Portfolio Website',
            description: 'Sample Matrix-inspired portfolio interface',
            language: 'Angular / TypeScript',
            stars: 0,
          ),
          _buildProjectCard(
            title: 'Flutter Mobile App',
            description: 'Sample mobile application built with Flutter',
            language: 'Dart / Flutter',
            stars: 0,
          ),
          _buildProjectCard(
            title: 'Sample API',
            description: 'Example REST API integration',
            language: 'Node.js / TypeScript',
            stars: 0,
          ),
          const SizedBox(height: 20),
          Center(
            child: TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/dashboard'),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Ver todos no GitHub'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Redes Sociais',
            style: TextStyle(
              fontFamily: 'Orbitron',
              color: MatrixTheme.primaryGreen,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          _buildSocialLink(
            icon: Icons.work,
            name: 'LinkedIn',
            username: '@seu-usuario',
            color: const Color(0xFF0077B5),
          ),
          _buildSocialLink(
            icon: Icons.code,
            name: 'GitHub',
            username: '@seu-usuario',
            color: Colors.grey,
          ),
          _buildSocialLink(
            icon: Icons.camera_alt,
            name: 'Instagram',
            username: '@seu-usuario',
            color: const Color(0xFFE4405F),
          ),
          _buildSocialLink(
            icon: Icons.chat,
            name: 'WhatsApp',
            username: '+55 00 00000-0000',
            color: const Color(0xFF25D366),
          ),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.open_in_new),
              label: const Text('Abrir Links'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction({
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
          border: Border.all(color: MatrixTheme.cardBorder),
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
            Text(
              subtitle,
              style: TextStyle(
                color: MatrixTheme.secondaryGreen.withOpacity(0.6),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MatrixTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MatrixTheme.cardBorder),
      ),
      child: Column(
        children: [
          Icon(icon, color: MatrixTheme.accentPurple, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Orbitron',
              color: MatrixTheme.primaryGreen,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: MatrixTheme.secondaryGreen.withOpacity(0.6),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectCard({
    required String title,
    required String description,
    required String language,
    required int stars,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MatrixTheme.cardBackground.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MatrixTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.folder,
                color: MatrixTheme.accentPurple,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: MatrixTheme.primaryGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    stars.toString(),
                    style: const TextStyle(color: MatrixTheme.secondaryGreen),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              color: MatrixTheme.secondaryGreen.withOpacity(0.8),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: MatrixTheme.accentPurple.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              language,
              style: const TextStyle(
                color: MatrixTheme.accentPurple,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialLink({
    required IconData icon,
    required String name,
    required String username,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MatrixTheme.cardBackground.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: MatrixTheme.primaryGreen,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  username,
                  style: TextStyle(
                    color: MatrixTheme.secondaryGreen.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: color.withOpacity(0.5)),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: MatrixTheme.backgroundDark,
        border: Border(
          top: BorderSide(color: MatrixTheme.cardBorder.withOpacity(0.5)),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        selectedItemColor: MatrixTheme.primaryGreen,
        unselectedItemColor: MatrixTheme.accentPurple.withOpacity(0.6),
        selectedLabelStyle: const TextStyle(
          fontFamily: 'ShareTechMono',
          fontSize: 11,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'ShareTechMono',
          fontSize: 10,
        ),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Início'),
          BottomNavigationBarItem(icon: Icon(Icons.rss_feed), label: 'Feed'),
          BottomNavigationBarItem(icon: Icon(Icons.code), label: 'Projetos'),
          BottomNavigationBarItem(icon: Icon(Icons.share), label: 'Redes'),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: MatrixTheme.cardBackground,
        title: const Text(
          'Sair',
          style: TextStyle(color: MatrixTheme.primaryGreen),
        ),
        content: const Text(
          'Deseja sair da sua conta?',
          style: TextStyle(color: MatrixTheme.secondaryGreen),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sair', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ApiService.clearAuth();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    }
  }
}
