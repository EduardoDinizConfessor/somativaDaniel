import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  String? _token;
  String? _userEmail;

  bool get isAuthenticated => _token != null;

  String? get token => _token;
  String? get userEmail => _userEmail;

  Future<bool> login(String email, String password) async {
    final resp = await ApiService.login(email, password);
    if (resp != null && resp['token'] != null) {
      _token = resp['token'];
      _userEmail = email;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> signup(String name, String email, String password) async {
    final success = await ApiService.signup(name, email, password);
    return success;
  }

  void logout() {
    _token = null;
    _userEmail = null;
    notifyListeners();
  }
}
