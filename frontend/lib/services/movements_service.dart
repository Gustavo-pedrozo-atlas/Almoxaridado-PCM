import '../config/api_config.dart';
import 'api_service.dart';

class MovementsService {
  final ApiService _apiService;

  MovementsService(this._apiService);

  Future<Map<String, dynamic>> getMovements({
    String? type,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    List<String> params = [];
    if (type != null && type.isNotEmpty) {
      params.add('type=$type');
    }
    if (status != null && status.isNotEmpty) {
      params.add('status=$status');
    }
    if (startDate != null) {
      params.add('start_date=${startDate.toIso8601String().split('T')[0]}');
    }
    if (endDate != null) {
      params.add('end_date=${endDate.toIso8601String().split('T')[0]}');
    }
    
    String endpoint = ApiConfig.movementsUrl;
    if (params.isNotEmpty) {
      endpoint += '?${params.join('&')}';
    }
    
    return await _apiService.get(endpoint);
  }

  Future<Map<String, dynamic>> getMovementById(String id) async {
    return await _apiService.get(ApiConfig.movementUrl(id));
  }

  Future<Map<String, dynamic>> createMovement(Map<String, dynamic> movementData) async {
    return await _apiService.post(ApiConfig.movementsUrl, movementData);
  }

  Future<Map<String, dynamic>> approveMovement(String id, {String? comments}) async {
    Map<String, dynamic> data = {};
    if (comments != null) {
      data['comments'] = comments;
    }
    return await _apiService.post(ApiConfig.approveMovementUrl(id), data);
  }

  Future<Map<String, dynamic>> cancelMovement(String id, {String? comments}) async {
    Map<String, dynamic> data = {};
    if (comments != null) {
      data['comments'] = comments;
    }
    return await _apiService.post(ApiConfig.cancelMovementUrl(id), data);
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    return await _apiService.get(ApiConfig.movementsDashboardUrl);
  }
}