import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  String? _userId;
  String? _firstName;

  bool get isAuthenticated => _isAuthenticated;
  String? get userId => _userId;
  String? get firstName => _firstName;

  AuthProvider() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userId = prefs.getString('userId');
    final firstName = prefs.getString('firstName');
    if (token != null && token.isNotEmpty) {
      _isAuthenticated = true;
      _userId = userId;
      _firstName = firstName;
      notifyListeners();
    }
  }

  Future<void> login(String username, String password) async {
    final res = await ApiService.post('/auth/login', {
      'username': username,
      'password': password,
    });
    final token = res['access_token'];
    final refreshToken = res['refresh_token'];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('refresh_token', refreshToken);

    // Récupérer le profil
    final me = await ApiService.get('/auth/me');
    final user = me['user'];
    await prefs.setString('userId', user['id']);
    await prefs.setString('firstName', user['first_name']);
    await DatabaseService.saveUser(user, token, refreshToken);

    _isAuthenticated = true;
    _userId = user['id'];
    _firstName = user['first_name'];
    notifyListeners();
  }

  Future<void> register(String username, String email, String firstName, String password) async {
    await ApiService.post('/auth/register', {
      'username': username,
      'email': email,
      'first_name': firstName,
      'password': password,
    });
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('refresh_token');
    await prefs.remove('userId');
    await prefs.remove('firstName');
    await DatabaseService.clearUser();
    _isAuthenticated = false;
    _userId = null;
    _firstName = null;
    notifyListeners();
  }
}
