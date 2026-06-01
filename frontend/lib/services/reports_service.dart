import '../config/api_config.dart';
import 'api_service.dart';

class ReportsService {
  final ApiService _apiService;

  ReportsService(this._apiService);

  Future<Map<String, dynamic>> getStockReport({
    String? categoryId,
    bool? criticalOnly,
  }) async {
    List<String> params = [];
    if (categoryId != null) {
      params.add('category_id=$categoryId');
    }
    if (criticalOnly == true) {
      params.add('critical_only=true');
    }
    
    String endpoint = ApiConfig.stockReportUrl;
    if (params.isNotEmpty) {
      endpoint += '?${params.join('&')}';
    }
    
    return await _apiService.get(endpoint);
  }

  Future<Map<String, dynamic>> getMovementsReport({
    DateTime? startDate,
    DateTime? endDate,
    String? type,
    String? userId,
  }) async {
    List<String> params = [];
    if (startDate != null) {
      params.add('start_date=${startDate.toIso8601String().split('T')[0]}');
    }
    if (endDate != null) {
      params.add('end_date=${endDate.toIso8601String().split('T')[0]}');
    }
    if (type != null) {
      params.add('type=$type');
    }
    if (userId != null) {
      params.add('user_id=$userId');
    }
    
    String endpoint = ApiConfig.movementsReportUrl;
    if (params.isNotEmpty) {
      endpoint += '?${params.join('&')}';
    }
    
    return await _apiService.get(endpoint);
  }

  Future<Map<String, dynamic>> getConsumptionReport({
    DateTime? startDate,
    DateTime? endDate,
    String? categoryId,
  }) async {
    List<String> params = [];
    if (startDate != null) {
      params.add('start_date=${startDate.toIso8601String().split('T')[0]}');
    }
    if (endDate != null) {
      params.add('end_date=${endDate.toIso8601String().split('T')[0]}');
    }
    if (categoryId != null) {
      params.add('category_id=$categoryId');
    }
    
    String endpoint = ApiConfig.consumptionReportUrl;
    if (params.isNotEmpty) {
      endpoint += '?${params.join('&')}';
    }
    
    return await _apiService.get(endpoint);
  }

  Future<Map<String, dynamic>> getAuditReport({
    DateTime? startDate,
    DateTime? endDate,
    String? action,
    String? userId,
  }) async {
    List<String> params = [];
    if (startDate != null) {
      params.add('start_date=${startDate.toIso8601String().split('T')[0]}');
    }
    if (endDate != null) {
      params.add('end_date=${endDate.toIso8601String().split('T')[0]}');
    }
    if (action != null) {
      params.add('action=$action');
    }
    if (userId != null) {
      params.add('user_id=$userId');
    }
    
    String endpoint = ApiConfig.auditReportUrl;
    if (params.isNotEmpty) {
      endpoint += '?${params.join('&')}';
    }
    
    return await _apiService.get(endpoint);
  }

  Future<Map<String, dynamic>> getDashboardReport() async {
    return await _apiService.get(ApiConfig.dashboardReportUrl);
  }

  Future<Map<String, dynamic>> exportCSV({
    String? reportType,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    List<String> params = [];
    if (reportType != null) {
      params.add('type=$reportType');
    }
    if (startDate != null) {
      params.add('start_date=${startDate.toIso8601String().split('T')[0]}');
    }
    if (endDate != null) {
      params.add('end_date=${endDate.toIso8601String().split('T')[0]}');
    }
    
    String endpoint = ApiConfig.exportCsvUrl;
    if (params.isNotEmpty) {
      endpoint += '?${params.join('&')}';
    }
    
    return await _apiService.get(endpoint);
  }
}