import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'APP_BASE_URL',
    defaultValue: 'https://api.example.com',
  );

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> _saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');
    if (userData != null) {
      return jsonDecode(userData);
    }
    return null;
  }

  static Future<void> clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  static Future<bool> isLoggedIn() async {
    final token = await _getToken();
    return token != null && token.isNotEmpty;
  }

  static Map<String, String> _headers({bool withAuth = false, String? token}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth && token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ========== AUTH ==========

  static Future<ApiResponse> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
    String? githubUsername,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: _headers(),
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
          'fullName': fullName,
          if (githubUsername != null) 'githubUsername': githubUsername,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        await _saveToken(data['token']);
        await _saveUser(data['user']);
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['error'] ?? 'Erro ao criar conta');
      }
    } catch (e) {
      return ApiResponse.error('Erro de conexão: $e');
    }
  }

  static Future<ApiResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers(),
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        await _saveToken(data['token']);
        await _saveUser(data['user']);
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['error'] ?? 'Email ou senha inválidos');
      }
    } catch (e) {
      return ApiResponse.error('Erro de conexão: $e');
    }
  }

  static Future<ApiResponse> getProfile() async {
    try {
      final token = await _getToken();
      if (token == null) {
        return ApiResponse.error('Não autenticado');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/auth/profile'),
        headers: _headers(withAuth: true, token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['error'] ?? 'Erro ao carregar perfil');
      }
    } catch (e) {
      return ApiResponse.error('Erro de conexão: $e');
    }
  }

  // ========== POSTS ==========

  static Future<ApiResponse> getPosts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts'),
        headers: _headers(),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error('Erro ao carregar posts');
      }
    } catch (e) {
      return ApiResponse.error('Erro de conexão: $e');
    }
  }

  static Future<ApiResponse> createPost({
    required String title,
    required String content,
    required String category,
    String? imageUrl,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return ApiResponse.error('Não autenticado');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/posts'),
        headers: _headers(withAuth: true, token: token),
        body: jsonEncode({
          'title': title,
          'content': content,
          'category': category,
          if (imageUrl != null) 'imageUrl': imageUrl,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['error'] ?? 'Erro ao criar post');
      }
    } catch (e) {
      return ApiResponse.error('Erro de conexão: $e');
    }
  }

  // ========== LIKES ==========

  static Future<ApiResponse> toggleLike(int postId) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return ApiResponse.error('Faça login para curtir');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/posts/$postId/like'),
        headers: _headers(withAuth: true, token: token),
        body: jsonEncode({}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['error'] ?? 'Erro ao curtir post');
      }
    } catch (e) {
      return ApiResponse.error('Erro de conexão: $e');
    }
  }

  // ========== COMMENTS ==========

  static Future<ApiResponse> getComments(int postId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts/$postId/comments'),
        headers: _headers(),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error('Erro ao carregar comentários');
      }
    } catch (e) {
      return ApiResponse.error('Erro de conexão: $e');
    }
  }

  static Future<ApiResponse> createComment({
    required int postId,
    required String content,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return ApiResponse.error('Faça login para comentar');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/posts/$postId/comments'),
        headers: _headers(withAuth: true, token: token),
        body: jsonEncode({'content': content}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['error'] ?? 'Erro ao criar comentário');
      }
    } catch (e) {
      return ApiResponse.error('Erro de conexão: $e');
    }
  }

  static Future<ApiResponse> deleteComment(int commentId) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return ApiResponse.error('Não autenticado');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/comments/$commentId'),
        headers: _headers(withAuth: true, token: token),
      );

      if (response.statusCode == 200) {
        return ApiResponse.success({'message': 'Comentário deletado'});
      } else {
        final data = jsonDecode(response.body);
        return ApiResponse.error(data['error'] ?? 'Erro ao deletar comentário');
      }
    } catch (e) {
      return ApiResponse.error('Erro de conexão: $e');
    }
  }
}

class ApiResponse {
  final bool success;
  final dynamic data;
  final String? error;
  String? get message => error;

  ApiResponse._({required this.success, this.data, this.error});

  factory ApiResponse.success(dynamic data) =>
      ApiResponse._(success: true, data: data);
  factory ApiResponse.error(String message) =>
      ApiResponse._(success: false, error: message);
}
