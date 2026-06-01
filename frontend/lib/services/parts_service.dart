import '../config/api_config.dart';
import 'api_service.dart';

class PartsService {
  final ApiService _apiService;

  PartsService(this._apiService);

  Future<Map<String, dynamic>> getParts({
    String? search,
    String? categoryId,
    bool? criticalStock,
    bool? minimumStock,
  }) async {
    if (criticalStock == true) {
      return await _apiService.get(ApiConfig.partsCriticalStockUrl);
    }
    if (minimumStock == true) {
      return await _apiService.get(ApiConfig.partsMinimumStockUrl);
    }
    
    // Build query parameters
    List<String> params = [];
    if (search != null && search.isNotEmpty) {
      params.add('search=$search');
    }
    if (categoryId != null) {
      params.add('category_id=$categoryId');
    }
    
    String endpoint = ApiConfig.partsUrl;
    if (params.isNotEmpty) {
      endpoint += '?${params.join('&')}';
    }
    
    return await _apiService.get(endpoint);
  }

  Future<Map<String, dynamic>> getPartById(String id) async {
    return await _apiService.get(ApiConfig.partUrl(id));
  }

  Future<Map<String, dynamic>> getPartsByCategory(String categoryId) async {
    return await _apiService.get(ApiConfig.partsByCategoryUrl(categoryId));
  }

  Future<Map<String, dynamic>> createPart(Map<String, dynamic> partData) async {
    return await _apiService.post(ApiConfig.partsUrl, partData);
  }

  Future<Map<String, dynamic>> updatePart(String id, Map<String, dynamic> partData) async {
    return await _apiService.put(ApiConfig.partUrl(id), partData);
  }

  Future<Map<String, dynamic>> deletePart(String id) async {
    return await _apiService.delete(ApiConfig.partUrl(id));
  }

  Future<Map<String, dynamic>> getCriticalStock() async {
    return await _apiService.get(ApiConfig.partsCriticalStockUrl);
  }

  Future<Map<String, dynamic>> getMinimumStock() async {
    return await _apiService.get(ApiConfig.partsMinimumStockUrl);
  }
}