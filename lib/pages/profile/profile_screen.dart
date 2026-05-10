import 'package:flutter/material.dart';
import '../../theme/matrix_theme.dart';
import '../../widgets/matrix_background.dart';
import '../../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await ApiService.getUser();
    setState(() {
      _user = user;
      _isLoading = false;
    });
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: MatrixTheme.cardBackground,
        title: const Text(
          'Sair da conta',
          style: TextStyle(color: MatrixTheme.primaryGreen),
        ),
        content: const Text(
          'Deseja realmente sair da sua conta?',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MEU PERFIL'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _handleLogout),
        ],
      ),
      body: MatrixBackground(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: MatrixTheme.primaryGreen,
                ),
              )
            : _user == null
            ? _buildNotLoggedIn()
            : _buildProfile(),
      ),
    );
  }

  Widget _buildNotLoggedIn() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_off,
              size: 80,
              color: MatrixTheme.primaryGreen.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            const Text(
              'Você não está logado',
              style: TextStyle(
                color: MatrixTheme.primaryGreen,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Faça login para acessar seu perfil',
              style: TextStyle(
                color: MatrixTheme.secondaryGreen.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              icon: const Icon(Icons.login),
              label: const Text('FAZER LOGIN'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text('Criar uma conta'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfile() {
    final username = _user?['username'] ?? 'Usuário';
    final email = _user?['email'] ?? '';
    final fullName = _user?['fullName'] ?? username;
    final githubUsername = _user?['githubUsername'] ?? '';
    final createdAt = _user?['createdAt'] ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Avatar e nome
          Container(
            padding: const EdgeInsets.all(24),
            decoration: MatrixTheme.glowBox,
            child: Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: MatrixTheme.primaryGreen,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: MatrixTheme.primaryGreen.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    backgroundColor: MatrixTheme.cardBackground,
                    child: Text(
                      username[0].toUpperCase(),
                      style: const TextStyle(
                        color: MatrixTheme.primaryGreen,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Orbitron',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  fullName,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    color: MatrixTheme.primaryGreen,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '@$username',
                  style: TextStyle(
                    color: MatrixTheme.accentPurple.withOpacity(0.8),
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Informações
          _buildInfoCard(icon: Icons.email, label: 'E-mail', value: email),
          if (githubUsername.isNotEmpty)
            _buildInfoCard(
              icon: Icons.code,
              label: 'GitHub',
              value: '@$githubUsername',
            ),
          if (createdAt.isNotEmpty)
            _buildInfoCard(
              icon: Icons.calendar_today,
              label: 'Membro desde',
              value: _formatDate(createdAt),
            ),
          const SizedBox(height: 24),

          // Ações
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: MatrixTheme.cardBackground.withOpacity(0.9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: MatrixTheme.cardBorder),
            ),
            child: Column(
              children: [
                _buildActionButton(
                  icon: Icons.edit,
                  label: 'Editar Perfil',
                  onTap: () {
                    // TODO: Implementar edição
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text('Em breve!')));
                  },
                ),
                const Divider(color: MatrixTheme.cardBorder),
                _buildActionButton(
                  icon: Icons.settings,
                  label: 'Configurações',
                  onTap: () {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text('Em breve!')));
                  },
                ),
                const Divider(color: MatrixTheme.cardBorder),
                _buildActionButton(
                  icon: Icons.logout,
                  label: 'Sair da conta',
                  color: Colors.red,
                  onTap: _handleLogout,
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MatrixTheme.cardBackground.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MatrixTheme.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: MatrixTheme.accentPurple, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: MatrixTheme.secondaryGreen.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: MatrixTheme.primaryGreen,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: color ?? MatrixTheme.primaryGreen, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: color ?? MatrixTheme.secondaryGreen,
                  fontSize: 15,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: MatrixTheme.cardBorder),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return dateStr;
    }
  }
}
