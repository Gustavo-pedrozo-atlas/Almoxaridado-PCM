import 'dart:async';
import '../data/mock_data.dart';
import '../config/app_mode.dart';

/// AuthProvider para modo WEB_PREVIEW
/// 
/// Este provider usa dados mockados em vez de API real.
/// Útil para desenvolvimento visual sem backend.
class AuthProviderPreview {
  Map<String, dynamic>? _user;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _accessToken;
  String? _refreshToken;

  Map<String, dynamic>? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get accessToken => _accessToken;
  String? get userName => _user?['name'];
  String? get userEmail => _user?['email'];
  String? get userRole => _user?['role'];

  Future<void> initialize() async {
    _isLoading = true;
    
    // Simula delay de rede
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Verifica se há token salvo (simulado)
    _isAuthenticated = false;
    _isLoading = false;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    
    // Simula delay de rede
    await Future.delayed(const Duration(milliseconds: 1000));
    
    // Valida credenciais mockadas
    if (email == 'admin@pcm.com.br' && password == 'admin123') {
      _user = MockData.adminUser;
      _isAuthenticated = true;
      _accessToken = 'mock_token_12345';
      _refreshToken = 'mock_refresh_token_67890';
      
      print('[WEB_PREVIEW] Login bem-sucedido: ${_user!['name']}');
    } else if (email == 'joao@pcm.com.br' && password == 'user123') {
      _user = MockData.regularUser;
      _isAuthenticated = true;
      _accessToken = 'mock_token_joao';
      _refreshToken = 'mock_refresh_token_joao';
      
      print('[WEB_PREVIEW] Login bem-sucedido: ${_user!['name']}');
    } else {
      _isLoading = false;
      return {
        'success': false,
        'error': 'Credenciais inválidas. Use admin@pcm.com.br / admin123'
      };
    }
    
    _isLoading = false;
    return {'success': true, 'user': _user};
  }

  Future<void> logout() async {
    _user = null;
    _isAuthenticated = false;
    _accessToken = null;
    _refreshToken = null;
    print('[WEB_PREVIEW] Logout realizado');
  }

  Future<bool> refreshAuthToken() async {
    if (_refreshToken != null) {
      _accessToken = 'mock_token_refreshed';
      return true;
    }
    return false;
  }

  Future<Map<String, dynamic>> getProfile() async {
    if (!_isAuthenticated) {
      return {'success': false, 'error': 'Não autenticado'};
    }
    return {'success': true, 'user': _user};
  }

  Future<void> loadProfile() async {
    // No preview mode, já temos o perfil
  }
}