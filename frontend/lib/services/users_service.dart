import '../config/api_config.dart';
import 'api_service.dart';

class UsersService {
  final ApiService _apiService;

  UsersService(this._apiService);

  Future<Map<String, dynamic>> getUsers({
    String? search,
    String? role,
    bool? activeOnly,
  }) async {
    List<String> params = [];
    if (search != null && search.isNotEmpty) {
      params.add('search=$search');
    }
    if (role != null && role.isNotEmpty) {
      params.add('role=$role');
    }
    if (activeOnly == true) {
      params.add('active_only=true');
    }
    
    String endpoint = ApiConfig.usersUrl;
    if (params.isNotEmpty) {
      endpoint += '?${params.join('&')}';
    }
    
    return await _apiService.get(endpoint);
  }

  Future<Map<String, dynamic>> getUserById(String id) async {
    return await _apiService.get(ApiConfig.userUrl(id));
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> userData) async {
    return await _apiService.post(ApiConfig.usersUrl, userData);
  }

  Future<Map<String, dynamic>> updateUser(String id, Map<String, dynamic> userData) async {
    return await _apiService.put(ApiConfig.userUrl(id), userData);
  }

  Future<Map<String, dynamic>> updateUserPassword(String id, {
    required String currentPassword,
    required String newPassword,
  }) async {
    return await _apiService.put(ApiConfig.userPasswordUrl(id), {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
  }

  Future<Map<String, dynamic>> deleteUser(String id) async {
    return await _apiService.delete(ApiConfig.userUrl(id));
  }
}