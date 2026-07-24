import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saas_user/app/app.locator.dart';
import 'api_client.dart';

class CompanyProfile {
  final String id;
  final String name;
  final String code;
  final String logo;
  final String themeColor;
  final String gst;
  final String currency;
  final String address;
  final String phone;
  final String email;
  final String subscriptionType;
  final int productLimit;
  final int userLimit;
  final int deviceLimit;

  CompanyProfile({
    required this.id,
    required this.name,
    required this.code,
    required this.logo,
    required this.themeColor,
    required this.gst,
    required this.currency,
    required this.address,
    required this.phone,
    required this.email,
    required this.subscriptionType,
    required this.productLimit,
    required this.userLimit,
    required this.deviceLimit,
  });

  factory CompanyProfile.fromJson(Map<String, dynamic> json) {
    return CompanyProfile(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      logo: json['logo'] ?? '',
      themeColor: json['themeColor'] ?? '#9600FF',
      gst: json['gst'] ?? '',
      currency: json['currency'] ?? 'USD',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      subscriptionType: json['subscriptionType'] ?? 'free',
      productLimit: json['productLimit'] ?? 10,
      userLimit: json['userLimit'] ?? 1,
      deviceLimit: json['deviceLimit'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'logo': logo,
      'themeColor': themeColor,
      'gst': gst,
      'currency': currency,
      'address': address,
      'phone': phone,
      'email': email,
      'subscriptionType': subscriptionType,
      'productLimit': productLimit,
      'userLimit': userLimit,
      'deviceLimit': deviceLimit,
    };
  }
}

class CompanyUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final List<String> permissions;

  CompanyUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.permissions,
  });

  factory CompanyUser.fromJson(Map<String, dynamic> json) {
    return CompanyUser(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'cashier',
      permissions: List<String>.from(json['permissions'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'permissions': permissions,
    };
  }
}

class AuthService {
  final _apiClient = locator<ApiClient>();

  CompanyUser? _currentUser;
  CompanyProfile? _currentCompany;

  CompanyUser? get currentUser => _currentUser;
  CompanyProfile? get currentCompany => _currentCompany;
  bool get isLoggedIn => _apiClient.isAuthenticated && _currentUser != null;

  Future<void> updateCachedCompany(CompanyProfile profile) async {
    _currentCompany = profile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cached_company', jsonEncode(profile.toJson()));
  }

  Future<void> updateCachedUser(CompanyUser user) async {
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cached_user', jsonEncode(user.toJson()));
  }

  Future<bool> checkSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userStr = prefs.getString('cached_user');
      final companyStr = prefs.getString('cached_company');

      if (userStr != null && companyStr != null && _apiClient.isAuthenticated) {
        _currentUser = CompanyUser.fromJson(jsonDecode(userStr));
        _currentCompany = CompanyProfile.fromJson(jsonDecode(companyStr));

        // Fetch fresh profiles from the backend to guarantee up-to-date roles, permissions, and limits
        try {
          final userResponse = await _apiClient.get('/customer/users/${_currentUser!.id}');
          if (userResponse['success'] == true) {
            final latestUser = CompanyUser.fromJson(userResponse['data']);
            await updateCachedUser(latestUser);
          }
        } catch (_) {}

        try {
          final compResponse = await _apiClient.get('/customer/company/profile');
          if (compResponse['success'] == true) {
            final latestCompany = CompanyProfile.fromJson(compResponse['data']);
            await updateCachedCompany(latestCompany);
          }
        } catch (_) {}

        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> login(String email, String password) async {
    final response = await _apiClient.post('/customer/auth/login', {
      'email': email,
      'password': password,
    });

    if (response['success'] == true) {
      final data = response['data'];
      await _apiClient.saveTokens(data['accessToken'], data['refreshToken']);

      final user = CompanyUser.fromJson(data['user']);
      final company = CompanyProfile.fromJson(data['company']);

      await updateCachedUser(user);
      await updateCachedCompany(company);
    } else {
      throw Exception(response['message'] ?? 'Login failed');
    }
  }

  Future<void> registerCompany(Map<String, dynamic> companyData) async {
    final response =
        await _apiClient.post('/customer/auth/register', companyData);

    if (response['success'] == true) {
      final data = response['data'];
      await _apiClient.saveTokens(data['accessToken'], data['refreshToken']);

      final user = CompanyUser.fromJson(data['user']);
      final company = CompanyProfile.fromJson(data['company']);

      await updateCachedUser(user);
      await updateCachedCompany(company);
    } else {
      throw Exception(response['message'] ?? 'Registration failed');
    }
  }

  Future<String> forgotPassword(String email) async {
    final response = await _apiClient.post('/customer/auth/forgot-password', {
      'email': email,
    });
    return response['resetToken'] ?? '';
  }

  Future<void> resetPassword(String resetToken, String newPassword) async {
    await _apiClient.post('/customer/auth/reset-password', {
      'resetToken': resetToken,
      'newPassword': newPassword,
    });
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    await _apiClient.put('/customer/auth/change-password', {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
    });
  }

  Future<void> logout() async {
    _currentUser = null;
    _currentCompany = null;
    await _apiClient.clearTokens();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('cached_user');
    await prefs.remove('cached_company');
  }
}
