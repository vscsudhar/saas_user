import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/api_client.dart';
import 'package:saas_user/services/auth_service.dart';

class UserRepository {
  final _apiClient = locator<ApiClient>();
  final _authService = locator<AuthService>();

  Future<Map<String, dynamic>> getUsers({
    String search = '',
    String role = '',
    int page = 1,
    int limit = 10,
  }) async {
    final queryParams = 'search=$search&role=$role&page=$page&limit=$limit';
    final response = await _apiClient.get('/customer/users?$queryParams');

    if (response['success'] == true) {
      final data = response['data'];
      final List usersJson = data['users'] ?? [];
      final usersList = usersJson.map((u) => CompanyUser.fromJson(u)).toList();
      return {
        'users': usersList,
        'total': data['total'] ?? 0,
        'page': data['page'] ?? 1,
        'totalPages': data['totalPages'] ?? 1,
      };
    } else {
      throw Exception(response['message'] ?? 'Failed to get users');
    }
  }

  Future<CompanyUser> getUser(String id) async {
    final response = await _apiClient.get('/customer/users/$id');
    if (response['success'] == true) {
      return CompanyUser.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to fetch user');
    }
  }

  Future<CompanyUser> createUser(Map<String, dynamic> userData) async {
    final response = await _apiClient.post('/customer/users', userData);
    if (response['success'] == true) {
      return CompanyUser.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to create user');
    }
  }

  Future<CompanyUser> updateUser(
      String id, Map<String, dynamic> userData) async {
    final response = await _apiClient.put('/customer/users/$id', userData);
    if (response['success'] == true) {
      return CompanyUser.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to update user');
    }
  }

  Future<void> deleteUser(String id) async {
    final response = await _apiClient.delete('/customer/users/$id');
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Failed to delete user');
    }
  }

  Future<CompanyUser> updateProfile(String name, String email) async {
    final response = await _apiClient.put('/customer/users/profile/update', {
      'name': name,
      'email': email,
    });
    if (response['success'] == true) {
      final user = CompanyUser.fromJson(response['data']);
      await _authService.updateCachedUser(user);
      return user;
    } else {
      throw Exception(response['message'] ?? 'Failed to update profile');
    }
  }
}
