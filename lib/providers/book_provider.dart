import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/api_service.dart';

class BookProvider extends ChangeNotifier {
  List<Book> _books = [];
  bool _loading = false;

  List<Book> get books => _books;
  bool get loading => _loading;

  final ApiService _api = ApiService();

  Future<void> loadBooks(String token) async {
    _loading = true;
    notifyListeners();
    try {
      _books = await _api.fetchBooks(token);
    } catch (e) {
      _books = [];
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> addBook(String token, Book book) async {
    final newBook = await _api.createBook(token, book);
    _books.insert(0, newBook);
    notifyListeners();
  }

  Future<void> updateBook(String token, int id, Book book) async {
    final updated = await _api.updateBook(token, id, book);
    final idx = _books.indexWhere((b) => b.id == id);
    if (idx != -1) _books[idx] = updated;
    notifyListeners();
  }

  Future<void> deleteBook(String token, int id) async {
    await _api.deleteBook(token, id);
    _books.removeWhere((b) => b.id == id);
    notifyListeners();
  }
}
