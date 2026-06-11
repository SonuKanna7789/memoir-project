import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _userName;
  String? _error;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get userName => _userName;
  String? get error => _error;

  Future<void> checkAuth() async {
    _api.setUnauthorizedCallback(_handleUnauthorized);
    _isLoggedIn = await _api.isLoggedIn();
    if (_isLoggedIn) {
      _userName = await _api.getUserName();
    }
    notifyListeners();
  }

  void _handleUnauthorized() {
    _isLoggedIn = false;
    _userName = null;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final auth = await _api.login(email, password);
      _isLoggedIn = true;
      _userName = auth.fullName;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String fullName, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final auth = await _api.register(fullName, email, password);
      _isLoggedIn = true;
      _userName = auth.fullName;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _api.logout();
    _isLoggedIn = false;
    _userName = null;
    notifyListeners();
  }

  String _parseError(dynamic e) {
    if (e is DioException) {
      debugPrint('Auth error — type: ${e.type}, message: ${e.message}, error: ${e.error}');
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          return 'Server is starting up — please wait 30 seconds and try again.';
        case DioExceptionType.connectionError:
          return 'Couldn\'t connect. Please check your internet and try again.';
        default:
          break;
      }
      final status = e.response?.statusCode;
      if (status == 409) return 'This email is already registered. Try logging in.';
      if (status == 401) return 'Incorrect email or password.';
      if (status == 400) {
        final msg = e.response?.data?['message'];
        return msg ?? 'Please check your details and try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
