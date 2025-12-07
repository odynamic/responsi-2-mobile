import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  String? _token;
  bool get isLoggedIn => _token != null;
  String? get token => _token;

  final ApiService _api = ApiService();

  AuthProvider() {
    loadToken();
  }

  Future<void> loadToken() async {
    final sp = await SharedPreferences.getInstance();
    _token = sp.getString('token');
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _api.login(email, password);
    if (res['status'] == 200) {
      final body = res['body'];
      _token = body['token'];
      final sp = await SharedPreferences.getInstance();
      await sp.setString('token', _token!);
      notifyListeners();
      return {'success': true};
    } else {
      return {'success': false, 'message': (res['body'] is Map && res['body']['message'] != null) ? res['body']['message'] : 'Login failed'};
    }
  }

  Future<Map<String, dynamic>> register(String name, String email, String password, String passwordConfirmation) async {
    final res = await _api.register(name, email, password, passwordConfirmation);
    if (res['status'] == 201) {
      final body = res['body'];
      _token = body['token'];
      final sp = await SharedPreferences.getInstance();
      await sp.setString('token', _token!);
      notifyListeners();
      return {'success': true};
    } else {
      return {'success': false, 'message': res['body']};
    }
  }

  Future<void> logout() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove('token');
    _token = null;
    notifyListeners();
  }
}
