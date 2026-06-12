import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  UserModel? _currentUser;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _token != null && _currentUser != null;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Map<String, dynamic> _requireMap(dynamic data, String contextLabel) {
    if (data is Map<String, dynamic>) return data;
    throw Exception('Unexpected $contextLabel response from server');
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/auth/login', {
        'email': email,
        'password': password,
      }, requireAuth: false);

      final data = _requireMap(_apiService.processResponse(response), 'login');
      if (data['token'] == null || data['user'] == null) {
        throw Exception('Login response was missing token or user details');
      }
      _token = data['token'];
      _currentUser = UserModel.fromJson(_requireMap(data['user'], 'user'));

      // Update token in API Service
      _apiService.setToken(_token);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/auth/register', {
        'name': name,
        'email': email,
        'password': password,
        'role': 'student',
      }, requireAuth: false);

      final data = _requireMap(_apiService.processResponse(response), 'register');
      if (data['token'] == null || data['user'] == null) {
        throw Exception('Register response was missing token or user details');
      }
      _token = data['token'];
      _currentUser = UserModel.fromJson(_requireMap(data['user'], 'user'));

      // Update token in API Service
      _apiService.setToken(_token);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/auth/forgotpassword', {
        'email': email,
      }, requireAuth: false);

      final data = _apiService.processResponse(response);
      _isLoading = false;
      notifyListeners();
      return {
        'resetToken': data['resetToken'],
        'otp': data['otp'] ?? '123456',
      };
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<bool> resetPassword(String resetToken, String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.put(
        '/auth/resetpassword/$resetToken',
        {'password': newPassword},
        requireAuth: false,
      );

      _apiService.processResponse(response);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _token = null;
    _currentUser = null;
    _isLoading = false;
    _errorMessage = null;
    _apiService.setToken(null);
    notifyListeners();
  }
}
