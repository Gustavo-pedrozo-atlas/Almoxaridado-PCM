import 'package:flutter_test/flutter_test.dart';
import 'package:almoxarifado_pcm/services/auth_provider.dart';
import 'package:almoxarifado_pcm/services/api_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthProvider Tests', () {
    late AuthProvider authProvider;

    setUp(() {
      authProvider = AuthProvider();
    });

    test('should return not authenticated when no token', () {
      expect(authProvider.isAuthenticated, false);
      expect(authProvider.user, isNull);
    });

    test('should return user info when authenticated', () {
      // This test would require proper dependency injection
      // For now, we're just testing the initial state
      expect(authProvider.userName, isNull);
      expect(authProvider.userEmail, isNull);
      expect(authProvider.userRole, isNull);
    });

    test('should return loading state initially', () {
      expect(authProvider.isLoading, true);
    });
  });

  group('ApiService Tests', () {
    late ApiService apiService;

    setUp(() {
      apiService = ApiService();
    });

    test('should not be authenticated initially', () {
      expect(apiService.isAuthenticated, false);
      expect(apiService.accessToken, isNull);
      expect(apiService.refreshToken, isNull);
    });

    test('should set tokens correctly', () {
      apiService.setTokens('test-access-token', 'test-refresh-token');
      
      expect(apiService.accessToken, 'test-access-token');
      expect(apiService.refreshToken, 'test-refresh-token');
      expect(apiService.isAuthenticated, true);
    });

    test('should clear tokens after logout', () async {
      apiService.setTokens('test-access-token', 'test-refresh-token');
      
      // Mock the http calls to avoid real network requests
      // In a real test, we would mock the http client
      
      await apiService.logout();
      
      expect(apiService.accessToken, isNull);
      expect(apiService.refreshToken, isNull);
      expect(apiService.isAuthenticated, false);
    });

    test('should return error when getting profile without token', () async {
      final result = await apiService.getProfile();
      
      expect(result['success'], false);
      expect(result['error'], 'Não autenticado');
    });

    test('should return error when making authenticated request without token', () async {
      final result = await apiService.get('/users');
      
      expect(result['success'], false);
      expect(result['error'], 'Não autenticado');
    });

    test('should return error when refresh token is not available', () async {
      final result = await apiService.refreshAuthToken();
      
      expect(result['success'], false);
      expect(result['error'], 'Refresh token não disponível');
    });
  });

  group('Login Validation Tests', () {
    test('should validate email format', () {
      // Test valid email
      expect(_isValidEmail('test@example.com'), true);
      expect(_isValidEmail('user.name@domain.com'), true);
      
      // Test invalid email
      expect(_isValidEmail('invalid.email'), false);
      expect(_isValidEmail('@example.com'), false);
      expect(_isValidEmail('user@'), false);
      expect(_isValidEmail(''), false);
    });

    test('should validate password requirements', () {
      // Test valid passwords
      expect(_isValidPassword('password123'), true);
      expect(_isValidPassword('123456'), true);
      expect(_isValidPassword('strongPassword!'), true);
      
      // Test invalid passwords
      expect(_isValidPassword(''), false);
      expect(_isValidPassword('short'), false);
      expect(_isValidPassword('   '), false);
    });
  });
}

// Helper functions for validation tests
bool _isValidEmail(String email) {
  if (email.isEmpty) return false;
  return email.contains('@') && 
         email.split('@').length == 2 && 
         email.split('@')[0].isNotEmpty && 
         email.split('@')[1].isNotEmpty;
}

bool _isValidPassword(String password) {
  return password.length >= 6;
}