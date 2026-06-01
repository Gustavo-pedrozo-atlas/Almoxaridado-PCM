import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiService {
  // URL base centralizada via ApiConfig
  String get _baseUrl => ApiConfig.baseUrl;
  String get _loginUrl => ApiConfig.loginUrl;
  String get _refreshUrl => ApiConfig.refreshTokenUrl;
  String get _logoutUrl => ApiConfig.logoutUrl;
  String get _meUrl => ApiConfig.profileUrl;

  String? _accessToken;
  String? _refreshToken;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  bool get isAuthenticated => _accessToken != null;

  void setTokens(String? token, String? refresh) {
    _accessToken = token;
    _refreshToken = refresh;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(_loginUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _accessToken = data['token'];
        _refreshToken = data['refreshToken'];
        return {'success': true, 'user': data['user']};
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'error': error['message'] ?? 'Falha na autenticação'
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Erro de conexão: ${e.toString()}'};
    }
  }

  Future<void> logout() async {
    if (_accessToken != null) {
      try {
        await http.post(
          Uri.parse(_logoutUrl),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_accessToken',
          },
        );
      } catch (e) {
        // Ignore errors on logout
      }
    }
    _accessToken = null;
    _refreshToken = null;
  }

  Future<Map<String, dynamic>> getProfile() async {
    if (_accessToken == null) {
      return {'success': false, 'error': 'Não autenticado'};
    }

    try {
      final response = await http.get(
        Uri.parse(_meUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_accessToken',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'user': data};
      } else {
        return {'success': false, 'error': 'Falha ao obter perfil'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erro de conexão: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> refreshAuthToken() async {
    if (_refreshToken == null) {
      return {'success': false, 'error': 'Refresh token não disponível'};
    }

    try {
      final response = await http.post(
        Uri.parse(_refreshUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': _refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _accessToken = data['token'];
        _refreshToken = data['refreshToken'];
        return {'success': true};
      } else {
        return {'success': false, 'error': 'Falha ao atualizar token'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erro de conexão: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> get(String endpoint) async {
    if (_accessToken == null) {
      return {'success': false, 'error': 'Não autenticado'};
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_accessToken',
        },
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else if (response.statusCode == 401) {
        // Try to refresh token
        final refreshResult = await refreshAuthToken();
        if (refreshResult['success']) {
          // Retry the request
          return get(endpoint);
        } else {
          return {'success': false, 'error': 'Sessão expirada'};
        }
      } else {
        final error = jsonDecode(response.body);
        return {'success': false, 'error': error['message'] ?? 'Erro na requisição'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erro de conexão: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    if (_accessToken == null) {
      return {'success': false, 'error': 'Não autenticado'};
    }

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_accessToken',
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else if (response.statusCode == 401) {
        final refreshResult = await refreshAuthToken();
        if (refreshResult['success']) {
          return post(endpoint, data);
        } else {
          return {'success': false, 'error': 'Sessão expirada'};
        }
      } else {
        final error = jsonDecode(response.body);
        return {'success': false, 'error': error['message'] ?? 'Erro na requisição'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erro de conexão: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> data) async {
    if (_accessToken == null) {
      return {'success': false, 'error': 'Não autenticado'};
    }

    try {
      final response = await http.put(
        Uri.parse('$_baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_accessToken',
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else if (response.statusCode == 401) {
        final refreshResult = await refreshAuthToken();
        if (refreshResult['success']) {
          return put(endpoint, data);
        } else {
          return {'success': false, 'error': 'Sessão expirada'};
        }
      } else {
        final error = jsonDecode(response.body);
        return {'success': false, 'error': error['message'] ?? 'Erro na requisição'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erro de conexão: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    if (_accessToken == null) {
      return {'success': false, 'error': 'Não autenticado'};
    }

    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_accessToken',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return {'success': true};
      } else if (response.statusCode == 401) {
        final refreshResult = await refreshAuthToken();
        if (refreshResult['success']) {
          return delete(endpoint);
        } else {
          return {'success': false, 'error': 'Sessão expirada'};
        }
      } else {
        final error = jsonDecode(response.body);
        return {'success': false, 'error': error['message'] ?? 'Erro na requisição'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Erro de conexão: ${e.toString()}'};
    }
  }
}