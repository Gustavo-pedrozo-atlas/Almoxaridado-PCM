/// Configuração centralizada da API
/// 
/// Esta classe gerencia a URL base da API de forma centralizada,
/// permitindo alteração via variáveis de ambiente ou --dart-define.
/// 
/// Uso:
/// ```dart
/// // Em desenvolvimento, use a URL padrão ou passe via --dart-define:
/// flutter run -d chrome --dart-define=API_URL=http://localhost:3334
/// 
/// // Em produção, configure a URL real da API:
/// flutter run -d chrome --dart-define=API_URL=https://api.seudominio.com
/// ```
class ApiConfig {
  /// URL base da API
  /// - Pode ser sobrescrita via --dart-define=API_URL=<url>
  /// - Valor padrão: http://localhost:3334
  static const String _baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:59835',
  );

  /// Obtém a URL base da API
  static String get baseUrl => _baseUrl;

  /// Obtém a URL completa para um endpoint
  static String getEndpoint(String endpoint) {
    // Remove barras duplas
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint.substring(1) : endpoint;
    final cleanBaseUrl = _baseUrl.endsWith('/') ? _baseUrl.substring(0, _baseUrl.length - 1) : _baseUrl;
    return '$cleanBaseUrl/$cleanEndpoint';
  }

  /// Endpoints de autenticação
  static String get loginUrl => getEndpoint('/auth/login');
  static String get refreshTokenUrl => getEndpoint('/auth/refresh');
  static String get logoutUrl => getEndpoint('/auth/logout');
  static String get profileUrl => getEndpoint('/auth/me');

  /// Endpoints de usuários
  static String get usersUrl => getEndpoint('/users');
  static String userUrl(String id) => getEndpoint('/users/$id');
  static String userPasswordUrl(String id) => getEndpoint('/users/$id/password');

  /// Endpoints de peças
  static String get partsUrl => getEndpoint('/parts');
  static String partUrl(String id) => getEndpoint('/parts/$id');
  static String partsByCategoryUrl(String categoryId) => getEndpoint('/parts/category/$categoryId');
  static String get partsCriticalStockUrl => getEndpoint('/parts/stock/critical');
  static String get partsMinimumStockUrl => getEndpoint('/parts/stock/minimum');

  /// Endpoints de movimentações
  static String get movementsUrl => getEndpoint('/movements');
  static String movementUrl(String id) => getEndpoint('/movements/$id');
  static String approveMovementUrl(String id) => getEndpoint('/movements/$id/approve');
  static String cancelMovementUrl(String id) => getEndpoint('/movements/$id/cancel');
  static String get movementsDashboardUrl => getEndpoint('/movements/dashboard/stats');

  /// Endpoints de relatórios
  static String get stockReportUrl => getEndpoint('/reports/stock');
  static String get movementsReportUrl => getEndpoint('/reports/movements');
  static String get consumptionReportUrl => getEndpoint('/reports/consumption');
  static String get auditReportUrl => getEndpoint('/reports/audit');
  static String get dashboardReportUrl => getEndpoint('/reports/dashboard');
  static String get exportCsvUrl => getEndpoint('/reports/export/csv');

  /// Timeout padrão para requisições (em milissegundos)
  static const Duration timeout = Duration(seconds: 30);

  /// Verifica se a URL da API está configurada corretamente
  static bool get isConfigured => _baseUrl.isNotEmpty && _baseUrl.startsWith('http');

  /// Verifica se está em ambiente de desenvolvimento
  static bool get isDevelopment => _baseUrl.contains('localhost') || _baseUrl.contains('127.0.0.1');

  /// Verifica se está em ambiente de produção
  static bool get isProduction => !isDevelopment && _baseUrl.startsWith('https');

  /// Imprime informações de debug da configuração
  static void debugPrint() {
    print('=== API Configuration ===');
    print('Base URL: $_baseUrl');
    print('Environment: ${isDevelopment ? 'Development' : isProduction ? 'Production' : 'Unknown'}');
    print('Configured: ${isConfigured ? 'Yes' : 'No'}');
    print('========================');
  }
}