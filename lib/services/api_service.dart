import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

class ApiService {
  final String baseUrl = 'http://127.0.0.1:8000/api';

  Future<Map<String, dynamic>> register(String name, String email, String password, String passwordConfirmation) async {
    final resp = await http.post(Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }));
    return {'status': resp.statusCode, 'body': _tryDecode(resp.body)};
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final resp = await http.post(Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}));
    return {'status': resp.statusCode, 'body': _tryDecode(resp.body)};
  }

  Future<List<Book>> fetchBooks(String token) async {
    final resp = await http.get(Uri.parse('$baseUrl/books'), headers: {'Authorization': 'Bearer $token'});
    if (resp.statusCode == 200) {
      final map = _tryDecode(resp.body);
      final list = (map['data'] as List).map((e) => Book.fromJson(e)).toList();
      return list;
    } else {
      throw Exception('Gagal memuat buku: ${resp.statusCode}');
    }
  }

  Future<Book> createBook(String token, Book book) async {
    final resp = await http.post(Uri.parse('$baseUrl/books'),
        headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'}, body: jsonEncode(book.toJson()));
    if (resp.statusCode == 201) {
      return Book.fromJson(_tryDecode(resp.body)['data']);
    }
    throw Exception('Gagal membuat buku: ${resp.statusCode}');
  }

  Future<Book> updateBook(String token, int id, Book book) async {
    final resp = await http.put(Uri.parse('$baseUrl/books/$id'),
        headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'}, body: jsonEncode(book.toJson()));
    if (resp.statusCode == 200) {
      return Book.fromJson(_tryDecode(resp.body)['data']);
    }
    throw Exception('Gagal update buku: ${resp.statusCode}');
  }

Future<void> deleteBook(String token, int id) async {
  final resp = await http.delete(
    Uri.parse('$baseUrl/books/$id'),
    headers: {'Authorization': 'Bearer $token'},
  );

  if (resp.statusCode != 200 && resp.statusCode != 204) {
    throw Exception('Gagal hapus buku: ${resp.statusCode}');
  }
}

  dynamic _tryDecode(String body) {
    try {
      return jsonDecode(body);
    } catch (e) {
      return body;
    }
  }
}
