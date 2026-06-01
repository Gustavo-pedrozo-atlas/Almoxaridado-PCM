import 'api_service.dart';
import 'auth_provider.dart';
import 'parts_service.dart';
import 'movements_service.dart';
import 'reports_service.dart';
import 'users_service.dart';

/// Service Locator - Centraliza e gerencia as instâncias dos serviços
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  
  factory ServiceLocator() {
    return _instance;
  }
  
  ServiceLocator._internal();

  // Singleton instances
  late final ApiService apiService;
  late final AuthProvider authProvider;
  late final PartsService partsService;
  late final MovementsService movementsService;
  late final ReportsService reportsService;
  late final UsersService usersService;

  /// Inicializa todos os serviços
  void initialize() {
    apiService = ApiService();
    authProvider = AuthProvider();
    partsService = PartsService(apiService);
    movementsService = MovementsService(apiService);
    reportsService = ReportsService(apiService);
    usersService = UsersService(apiService);
  }

  /// Reseta todos os serviços (útil para logout)
  void reset() {
    // Não resetamos o apiService pois ele é stateless
    // Apenas criamos novas instâncias se necessário
  }

  /// Obtém o ServiceLocator (singleton)
  static ServiceLocator get instance => _instance;
}

/// Inicializa o ServiceLocator
final serviceLocator = ServiceLocator();