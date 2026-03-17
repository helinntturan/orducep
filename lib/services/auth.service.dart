import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.model.dart';
import '../utils/constants.dart';

class AuthService {
  bool _isAuthenticated = false;
  String? _userRole;
  User? _loggedInUser;

  bool get isAuthenticated => _isAuthenticated;
  String? get userRole => _userRole;
  User? get loggedInUser => _loggedInUser;

  AuthService();

  Future<void> initAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('orducep_user');
    if (saved != null) {
      try {
        _loggedInUser = User.fromJson(jsonDecode(saved));
        _isAuthenticated = true;
        _userRole = prefs.getString('orducep_role') ?? 'user';
      } catch (e) {
        // ignore
      }
    }
  }

  Future<String> login(String identityNo, String password, String role) async {
    if (role == 'admin') {
      _userRole = 'admin';
      _isAuthenticated = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('orducep_role', 'admin');
      return 'success';
    }

    if (identityNo.isEmpty || password.isEmpty) {
      return 'Lütfen T.C. kimlik no ve şifre giriniz.';
    }

    try {
      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/Auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'identityNumber': identityNo,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        _loggedInUser = User.fromJson(res);
        _userRole = 'user';
        _isAuthenticated = true;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('orducep_user', jsonEncode(_loggedInUser!.toJson()));
        await prefs.setString('orducep_role', 'user');
        return 'success';
      } else {
        final error = jsonDecode(response.body);
        return error['message'] ?? error['Message'] ?? 'Giriş başarısız.';
      }
    } catch (e) {
      return 'Bağlantı hatası: Sunucuya ulaşılamıyor.';
    }
  }

  Future<String> register(RegisterForm form, bool isRelative) async {
    if (form.identityNumber.isEmpty || form.password.isEmpty || form.firstName.isEmpty || form.lastName.isEmpty) {
      return 'T.C. kimlik no, ad, soyad ve şifre alanları zorunludur.';
    }
    if (form.password.length < 6) {
      return 'Şifre en az 6 karakter olmalıdır.';
    }

    try {
      final body = form.toJson();
      if (!isRelative) {
         body['relation'] = 'Kendisi';
      }

      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/Auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return 'success';
      } else {
        final error = jsonDecode(response.body);
        return error['message'] ?? error['Message'] ?? 'Kayıt başarısız.';
      }
    } catch (e) {
      return 'Bağlantı hatası: Kayıt yapılamadı.';
    }
  }

  Future<String> changePassword(String currentPassword, String newPassword) async {
    if (_loggedInUser == null) return 'Kullanıcı bulunamadı.';
    if (newPassword.length < 6) return 'Yeni şifre en az 6 karakter olmalıdır.';

    try {
      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/Auth/change-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': _loggedInUser!.id,
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return 'success';
      } else {
        final body = jsonDecode(response.body);
        return body['message'] ?? body['Message'] ?? 'Şifre değiştirilemedi.';
      }
    } catch (e) {
       return 'Şifre değiştirme başarısız. Hata: $e';
    }
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _userRole = null;
    _loggedInUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('orducep_user');
    await prefs.remove('orducep_role');
  }
}
