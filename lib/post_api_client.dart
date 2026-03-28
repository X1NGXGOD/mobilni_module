import 'dart:convert';

import 'package:http/http.dart' as http;

/// Помилка REST-запиту з опційним HTTP-кодом (завдання 3).
class ApiException implements Exception {
  ApiException(this.message, [this.statusCode]);

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException: $message${statusCode != null ? ' ($statusCode)' : ''}';
}

/// Клієнт для https://jsonplaceholder.typicode.com/posts
class PostApiClient {
  PostApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? 'https://jsonplaceholder.typicode.com';

  final http.Client _client;
  final String _baseUrl;

  /// Деякі CDN повертають 403 без «людського» User-Agent.
  static const _baseHeaders = {
    'Accept': 'application/json',
    'User-Agent': 'ModularControl/1.0 (Flutter)',
  };

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Future<List<Map<String, dynamic>>> getPosts() async {
    try {
      final response = await _client.get(_uri('/posts'), headers: _baseHeaders);
      if (response.statusCode != 200) {
        throw ApiException('Не вдалося завантажити пости', response.statusCode);
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw ApiException('Некоректний формат відповіді: очікувався список', response.statusCode);
      }
      return decoded
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(e.toString(), null);
    }
  }

  Future<Map<String, dynamic>> getPostById(int id) async {
    try {
      final response = await _client.get(_uri('/posts/$id'), headers: _baseHeaders);
      if (response.statusCode != 200) {
        throw ApiException('Пост не знайдено', response.statusCode);
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw ApiException('Некоректний формат відповіді', response.statusCode);
      }
      return Map<String, dynamic>.from(decoded);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(e.toString(), null);
    }
  }

  Future<Map<String, dynamic>> createPost(String title, String body, int userId) async {
    try {
      final response = await _client.post(
        _uri('/posts'),
        headers: {
          ..._baseHeaders,
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({'title': title, 'body': body, 'userId': userId}),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ApiException('Не вдалося створити пост', response.statusCode);
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw ApiException('Некоректний формат відповіді', response.statusCode);
      }
      return Map<String, dynamic>.from(decoded);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(e.toString(), null);
    }
  }

  /// [true], якщо сервер повернув 200 OK.
  Future<bool> deletePost(int id) async {
    try {
      final response = await _client.delete(_uri('/posts/$id'), headers: _baseHeaders);
      return response.statusCode == 200;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(e.toString(), null);
    }
  }

  void dispose() {
    _client.close();
  }
}
