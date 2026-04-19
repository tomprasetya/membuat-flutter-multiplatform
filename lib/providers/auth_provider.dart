import 'package:flutter/material.dart';
import '../models/user_model.dart';

/// Provider untuk mengelola state autentikasi pengguna.
class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  /// Login pengguna dengan email dan password.
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      // Simulasi delay network call
      await Future.delayed(const Duration(seconds: 1));

      // Validasi sederhana (mock)
      if (email.isNotEmpty && password.length >= 6) {
        _user = UserModel(
          id: '1',
          email: email,
          name: email.split('@').first,
        );
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Email atau password tidak valid';
        _setLoading(false);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  /// Register pengguna baru.
  Future<bool> register(String name, String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      // Simulasi delay network call
      await Future.delayed(const Duration(seconds: 1));

      // Validasi sederhana (mock)
      if (name.isNotEmpty && email.isNotEmpty && password.length >= 6) {
        _user = UserModel(
          id: '1',
          email: email,
          name: name,
        );
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Data tidak valid. Password minimal 6 karakter.';
        _setLoading(false);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  /// Logout pengguna.
  void logout() {
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear error message.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
