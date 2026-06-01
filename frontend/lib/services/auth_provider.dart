import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  Map<String, dynamic>? _user;
  bool _isLoading = true;
  bool _isAuthenticated = false;

  Map<String, dynamic>? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get accessToken => _apiService.accessToken;

  String? get userName => _user?['name'];
  String? get userEmail => _user?['email'];
  String? get userRole => _user?['role'];
  String? get userAvatar => _user?['avatar_url'];

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      
      if (token != null && !JwtDecoder.isExpired(token)) {
        _apiService.setTokens(token, prefs.getString('refresh_token'));
        final profileResult = await _apiService.getProfile();
        
        if (profileResult['success']) {
          _user = profileResult['user'];
          _isAuthenticated = true;
        }
      }
    } catch (e) {
      print('Error initializing auth: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final result = await _apiService.login(email, password);
      
      if (result['success']) {
        _user = result['user'];
        _isAuthenticated = true;
        
        // Save tokens
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', _apiService.accessToken!);
        await prefs.setString('refresh_token', _apiService.refreshToken!);
        
        notifyListeners();
      }
      
      return result;
    } catch (e) {
      return {'success': false, 'error': 'Erro de conexão: ${e.toString()}'};
    }
  }

  Future<void> logout() async {
    await _apiService.logout();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    
    _user = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<bool> refreshAuthToken() async {
    final result = await _apiService.refreshAuthToken();
    
    if (result['success'] == true) {
      final prefs = await SharedPreferences.getInstance();
      if (_apiService.accessToken != null) {
        await prefs.setString('access_token', _apiService.accessToken!);
      }
      if (_apiService.refreshToken != null) {
        await prefs.setString('refresh_token', _apiService.refreshToken!);
      }
      return true;
    }
    
    return false;
  }

  Future<void> loadProfile() async {
    if (!_isAuthenticated) return;
    
    final result = await _apiService.getProfile();
    if (result['success']) {
      _user = result['user'];
      notifyListeners();
    }
  }
}