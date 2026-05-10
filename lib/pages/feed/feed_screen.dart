import 'package:flutter/material.dart';
import '../../theme/matrix_theme.dart';
import '../../widgets/matrix_background.dart';
import '../../services/api_service.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  List<dynamic> _posts = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ApiService.getPosts();
      if (response.success) {
        // A API retorna { posts: [...], total: ... }
        final data = response.data;
        final posts = data is Map ? (data['posts'] as List? ?? []) : [];
        setState(() {
          _posts = posts;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = response.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Erro ao carregar posts: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FEED'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadPosts),
        ],
      ),
      body: MatrixBackground(child: _buildContent()),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreatePostDialog,
        backgroundColor: MatrixTheme.primaryGreen,
        child: const Icon(Icons.add, color: MatrixTheme.background),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: MatrixTheme.primaryGreen),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.withOpacity(0.7),
            ),
            const SizedBox(height: 16),
            Text(
              _error!,
              style: const TextStyle(color: MatrixTheme.secondaryGreen),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPosts,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    if (_posts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.rss_feed,
              size: 64,
              color: MatrixTheme.primaryGreen.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'Nenhum post ainda',
              style: TextStyle(color: MatrixTheme.secondaryGreen, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              'Seja o primeiro a postar!',
              style: TextStyle(color: MatrixTheme.accentPurple),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPosts,
      color: MatrixTheme.primaryGreen,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _posts.length,
        itemBuilder: (context, index) {
          final post = _posts[index];
          return _buildPostCard(post, index);
        },
      ),
    );
  }

  Widget _buildPostCard(dynamic post, int index) {
    // A API retorna 'author' não 'user'
    final author = post['author'] ?? {};
    final username = author['username'] ?? 'Anônimo';
    final postId = post['id'];
    final title = post['title'] ?? '';
    final content = post['content'] ?? '';
    final category = post['category'] ?? '';
    final createdAt = post['createdAt'] ?? '';
    final likesCount = post['likesCount'] ?? 0;
    final commentsCount = post['commentsCount'] ?? 0;
    final isLiked = post['isLikedByCurrentUser'] ?? false;

    // Emoji da categoria
    String categoryEmoji = '💻';
    if (category == 'jogos') categoryEmoji = '🎮';
    if (category == 'bateria') categoryEmoji = '🥁';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MatrixTheme.cardBackground.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MatrixTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              CircleAvatar(
                backgroundColor: MatrixTheme.accentPurple,
                child: Text(
                  username.isNotEmpty ? username[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '@$username',
                          style: const TextStyle(
                            color: MatrixTheme.primaryGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          categoryEmoji,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    Text(
                      _formatDate(createdAt),
                      style: TextStyle(
                        color: MatrixTheme.secondaryGreen.withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (title.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: MatrixTheme.primaryGreen,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          const SizedBox(height: 8),
          // Content
          Text(
            content,
            style: const TextStyle(
              color: MatrixTheme.secondaryGreen,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 12),
          // Actions
          Row(
            children: [
              _buildLikeButton(postId, likesCount, isLiked, index),
              const SizedBox(width: 24),
              _buildCommentButton(postId, commentsCount, title),
              const Spacer(),
              _buildActionButton(Icons.share, '', () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLikeButton(int postId, int likesCount, bool isLiked, int index) {
    return GestureDetector(
      onTap: () => _toggleLike(postId, index),
      child: Row(
        children: [
          Icon(
            isLiked ? Icons.favorite : Icons.favorite_border,
            size: 20,
            color: isLiked ? Colors.red : MatrixTheme.accentPurple,
          ),
          const SizedBox(width: 4),
          Text(
            likesCount.toString(),
            style: TextStyle(
              color: isLiked ? Colors.red : MatrixTheme.accentPurple,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentButton(int postId, int commentsCount, String postTitle) {
    return GestureDetector(
      onTap: () => _showCommentsSheet(postId, postTitle),
      child: Row(
        children: [
          const Icon(
            Icons.chat_bubble_outline,
            size: 20,
            color: MatrixTheme.accentPurple,
          ),
          const SizedBox(width: 4),
          Text(
            commentsCount.toString(),
            style: const TextStyle(
              color: MatrixTheme.accentPurple,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleLike(int postId, int index) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    final response = await ApiService.toggleLike(postId);

    if (response.success) {
      final data = response.data;
      setState(() {
        _posts[index]['isLikedByCurrentUser'] = data['liked'];
        _posts[index]['likesCount'] = data['likesCount'];
      });
    } else {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(response.message ?? 'Erro ao curtir'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showCommentsSheet(int postId, String postTitle) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CommentsSheet(
        postId: postId,
        postTitle: postTitle,
        onCommentAdded: _loadPosts,
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: MatrixTheme.accentPurple),
          if (label.isNotEmpty) ...[
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: MatrixTheme.accentPurple,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inMinutes < 1) return 'agora';
      if (diff.inMinutes < 60) return 'há ${diff.inMinutes}m';
      if (diff.inHours < 24) return 'há ${diff.inHours}h';
      if (diff.inDays < 7) return 'há ${diff.inDays}d';
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return '';
    }
  }

  void _showCreatePostDialog() {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    String selectedCategory = 'programacao';

    // Salva referência ao ScaffoldMessenger antes de abrir o diálogo
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: MatrixTheme.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: MatrixTheme.cardBorder),
          ),
          title: Row(
            children: [
              Icon(Icons.edit, color: MatrixTheme.primaryGreen, size: 24),
              const SizedBox(width: 8),
              const Text(
                'Novo Post',
                style: TextStyle(color: MatrixTheme.primaryGreen),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Campo Título
                  TextField(
                    controller: titleController,
                    maxLength: 200,
                    style: const TextStyle(color: MatrixTheme.secondaryGreen),
                    decoration: InputDecoration(
                      labelText: 'Título',
                      labelStyle: TextStyle(
                        color: MatrixTheme.primaryGreen.withOpacity(0.8),
                      ),
                      hintText: 'Digite o título do post',
                      hintStyle: TextStyle(
                        color: MatrixTheme.secondaryGreen.withOpacity(0.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: MatrixTheme.cardBorder,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: MatrixTheme.primaryGreen,
                        ),
                      ),
                      filled: true,
                      fillColor: MatrixTheme.background.withOpacity(0.5),
                      counterStyle: const TextStyle(
                        color: MatrixTheme.accentPurple,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Categoria
                  const Text(
                    'Categoria',
                    style: TextStyle(
                      color: MatrixTheme.primaryGreen,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildCategoryChip(
                        '💻',
                        'programacao',
                        selectedCategory,
                        (cat) => setDialogState(() => selectedCategory = cat),
                      ),
                      const SizedBox(width: 8),
                      _buildCategoryChip(
                        '🎮',
                        'jogos',
                        selectedCategory,
                        (cat) => setDialogState(() => selectedCategory = cat),
                      ),
                      const SizedBox(width: 8),
                      _buildCategoryChip(
                        '🥁',
                        'bateria',
                        selectedCategory,
                        (cat) => setDialogState(() => selectedCategory = cat),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Campo Conteúdo
                  TextField(
                    controller: contentController,
                    maxLines: 5,
                    maxLength: 2000,
                    style: const TextStyle(color: MatrixTheme.secondaryGreen),
                    decoration: InputDecoration(
                      labelText: 'Conteúdo',
                      labelStyle: TextStyle(
                        color: MatrixTheme.primaryGreen.withOpacity(0.8),
                      ),
                      hintText:
                          'O que você quer compartilhar? (mínimo 10 caracteres)',
                      hintStyle: TextStyle(
                        color: MatrixTheme.secondaryGreen.withOpacity(0.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: MatrixTheme.cardBorder,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: MatrixTheme.primaryGreen,
                        ),
                      ),
                      filled: true,
                      fillColor: MatrixTheme.background.withOpacity(0.5),
                      counterStyle: const TextStyle(
                        color: MatrixTheme.accentPurple,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancelar',
                style: TextStyle(
                  color: MatrixTheme.secondaryGreen.withOpacity(0.7),
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                final title = titleController.text.trim();
                final content = contentController.text.trim();

                // Validações
                if (title.length < 3) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text('Título deve ter pelo menos 3 caracteres'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }

                if (content.length < 10) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Conteúdo deve ter pelo menos 10 caracteres',
                      ),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }

                // Fecha o diálogo primeiro
                Navigator.pop(dialogContext);

                // Mostra indicador de carregamento
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text('Publicando...'),
                      ],
                    ),
                    backgroundColor: MatrixTheme.accentPurple,
                    duration: Duration(seconds: 5),
                  ),
                );

                final response = await ApiService.createPost(
                  title: title,
                  content: content,
                  category: selectedCategory,
                );

                // Esconde snackbar anterior
                scaffoldMessenger.hideCurrentSnackBar();

                if (response.success) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 12),
                          Text('Post publicado com sucesso!'),
                        ],
                      ),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                  _loadPosts();
                } else {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.error, color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              response.message ?? 'Erro ao criar post',
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.send, size: 18),
              label: const Text('Publicar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: MatrixTheme.primaryGreen,
                foregroundColor: MatrixTheme.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(
    String emoji,
    String category,
    String selected,
    Function(String) onSelect,
  ) {
    final isSelected = category == selected;
    return GestureDetector(
      onTap: () => onSelect(category),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? MatrixTheme.primaryGreen.withOpacity(0.3)
              : MatrixTheme.background.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? MatrixTheme.primaryGreen
                : MatrixTheme.cardBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 20)),
      ),
    );
  }
}

// ========== COMMENTS SHEET ==========

class _CommentsSheet extends StatefulWidget {
  final int postId;
  final String postTitle;
  final VoidCallback onCommentAdded;

  const _CommentsSheet({
    required this.postId,
    required this.postTitle,
    required this.onCommentAdded,
  });

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  List<dynamic> _comments = [];
  bool _isLoading = true;
  final _commentController = TextEditingController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    setState(() => _isLoading = true);

    final response = await ApiService.getComments(widget.postId);

    if (response.success) {
      final data = response.data;
      setState(() {
        _comments = data is Map ? (data['comments'] as List? ?? []) : [];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    setState(() => _isSending = true);

    final response = await ApiService.createComment(
      postId: widget.postId,
      content: content,
    );

    setState(() => _isSending = false);

    if (response.success) {
      _commentController.clear();
      _loadComments();
      widget.onCommentAdded();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? 'Erro ao comentar'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inMinutes < 1) return 'agora';
      if (diff.inMinutes < 60) return 'há ${diff.inMinutes}m';
      if (diff.inHours < 24) return 'há ${diff.inHours}h';
      if (diff.inDays < 7) return 'há ${diff.inDays}d';
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: MatrixTheme.cardBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: MatrixTheme.cardBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.chat_bubble, color: MatrixTheme.primaryGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Comentários',
                    style: const TextStyle(
                      color: MatrixTheme.primaryGreen,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: MatrixTheme.secondaryGreen,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(color: MatrixTheme.cardBorder),
          // Comments List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: MatrixTheme.primaryGreen,
                    ),
                  )
                : _comments.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 48,
                          color: MatrixTheme.secondaryGreen.withOpacity(0.5),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Nenhum comentário ainda',
                          style: TextStyle(color: MatrixTheme.secondaryGreen),
                        ),
                        const Text(
                          'Seja o primeiro a comentar!',
                          style: TextStyle(
                            color: MatrixTheme.accentPurple,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _comments.length,
                    itemBuilder: (context, index) {
                      final comment = _comments[index];
                      final author = comment['author'] ?? {};
                      final username = author['username'] ?? 'Anônimo';
                      final content = comment['content'] ?? '';
                      final createdAt = comment['createdAt'] ?? '';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: MatrixTheme.background.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: MatrixTheme.cardBorder.withOpacity(0.5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: MatrixTheme.accentPurple,
                                  child: Text(
                                    username.isNotEmpty
                                        ? username[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '@$username',
                                  style: const TextStyle(
                                    color: MatrixTheme.primaryGreen,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  _formatDate(createdAt),
                                  style: TextStyle(
                                    color: MatrixTheme.secondaryGreen
                                        .withOpacity(0.6),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              content,
                              style: const TextStyle(
                                color: MatrixTheme.secondaryGreen,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          // Comment Input
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: MediaQuery.of(context).viewInsets.bottom + 12,
            ),
            decoration: BoxDecoration(
              color: MatrixTheme.background,
              border: Border(top: BorderSide(color: MatrixTheme.cardBorder)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    style: const TextStyle(color: MatrixTheme.secondaryGreen),
                    decoration: InputDecoration(
                      hintText: 'Escreva um comentário...',
                      hintStyle: TextStyle(
                        color: MatrixTheme.secondaryGreen.withOpacity(0.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: MatrixTheme.cardBorder,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: MatrixTheme.primaryGreen,
                        ),
                      ),
                      filled: true,
                      fillColor: MatrixTheme.cardBackground,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: MatrixTheme.primaryGreen,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: _isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: MatrixTheme.background,
                            ),
                          )
                        : const Icon(Icons.send, color: MatrixTheme.background),
                    onPressed: _isSending ? null : _sendComment,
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
