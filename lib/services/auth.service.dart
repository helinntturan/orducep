import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.model.dart';
import '../models/register_form.model.dart';

class AuthService extends ChangeNotifier {
  User? _loggedInUser;

  User? get loggedInUser => _loggedInUser;
  bool get isAuthenticated => _loggedInUser != null;
  String get userRole => _loggedInUser?.role ?? 'user';

  AuthService() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson != null) {
      _loggedInUser = User.fromJson(jsonDecode(userJson));
      notifyListeners();
    }
  }

  Future<String> login(String tcNo, String password, String role) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Simple validation
    if (tcNo.length < 11 && role == 'user') return 'Geçersiz T.C. Kimlik No';
    if (password.isEmpty) return 'Şifre boş olamaz';

    if (role == 'admin') {
      _loggedInUser = User(
        id: "admin_1", 
        name: "Süper Yönetici", 
        firstName: "Süper",
        lastName: "Yönetici",
        email: "admin@orducep.com", 
        role: "admin"
      );
    } else {
      _loggedInUser = User(
        id: "user_1", 
        name: "Mustafa Kemal Atatürk", 
        firstName: "Mustafa Kemal",
        lastName: "Atatürk",
        email: "user@example.com", 
        role: "user",
        identityNumber: tcNo,
        relation: "Asıl",
      );
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(_loggedInUser!.toJson()));
    
    notifyListeners();
    return 'success';
  }

  Future<String> register(RegisterForm form, bool isRelative) async {
    await Future.delayed(const Duration(seconds: 1));
    _loggedInUser = User(
      id: "user_new", 
      name: "${form.firstName} ${form.lastName}", 
      firstName: form.firstName,
      lastName: form.lastName,
      email: "${form.identityNumber}@orducep.com", 
      role: "user",
      identityNumber: form.identityNumber,
      relation: form.relation,
      ownerFirstName: form.ownerFirstName ?? '',
      ownerLastName: form.ownerLastName ?? '',
      ownerRank: form.ownerRank ?? '',
    );
    notifyListeners();
    return 'success';
  }

  Future<String> changePassword(String oldPass, String newPass) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return 'success';
  }

  Future<void> logout() async {
    _loggedInUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    notifyListeners();
  }
}
