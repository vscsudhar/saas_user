import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/api_client.dart';
import 'package:saas_user/services/auth_service.dart';

class CompanyRepository {
  final _apiClient = locator<ApiClient>();
  final _authService = locator<AuthService>();

  Future<CompanyProfile> getCompanyProfile() async {
    final response = await _apiClient.get('/customer/company/profile');
    if (response['success'] == true) {
      final profile = CompanyProfile.fromJson(response['data']);
      await _authService.updateCachedCompany(profile);
      return profile;
    } else {
      throw Exception(response['message'] ?? 'Failed to load profile');
    }
  }

  Future<CompanyProfile> updateCompanyProfile(
      Map<String, dynamic> profileData) async {
    final response =
        await _apiClient.put('/customer/company/profile', profileData);
    if (response['success'] == true) {
      final profile = CompanyProfile.fromJson(response['data']);
      await _authService.updateCachedCompany(profile);
      return profile;
    } else {
      throw Exception(response['message'] ?? 'Failed to update profile');
    }
  }

  Future<CompanyProfile> upgradeSubscription(String type) async {
    final response = await _apiClient.put(
      '/customer/company/subscription/upgrade',
      {'subscriptionType': type},
    );
    if (response['success'] == true) {
      final profile = CompanyProfile.fromJson(response['data']);
      await _authService.updateCachedCompany(profile);
      return profile;
    } else {
      throw Exception(response['message'] ?? 'Failed to upgrade plan');
    }
  }

  Future<List<PricingPlan>> getPricingPlans() async {
    final response = await _apiClient.get('/plans');
    if (response['success'] == true) {
      final List list = response['data'] ?? [];
      return list.map((p) => PricingPlan.fromJson(p)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to load plans');
    }
  }
}

class PricingPlan {
  final String id;
  final String name;
  final String code;
  final double monthlyPrice;
  final double yearlyPrice;
  final int userLimit;
  final int deviceLimit;
  final int productLimit;
  final int customerLimit;
  final int storageLimit;
  final bool isActive;

  PricingPlan({
    required this.id,
    required this.name,
    required this.code,
    required this.monthlyPrice,
    required this.yearlyPrice,
    required this.userLimit,
    required this.deviceLimit,
    required this.productLimit,
    required this.customerLimit,
    required this.storageLimit,
    required this.isActive,
  });

  factory PricingPlan.fromJson(Map<String, dynamic> json) {
    return PricingPlan(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      monthlyPrice: (json['monthlyPrice'] as num?)?.toDouble() ?? 0.0,
      yearlyPrice: (json['yearlyPrice'] as num?)?.toDouble() ?? 0.0,
      userLimit: json['userLimit'] ?? 0,
      deviceLimit: json['deviceLimit'] ?? 0,
      productLimit: json['productLimit'] ?? 0,
      customerLimit: json['customerLimit'] ?? 0,
      storageLimit: json['storageLimit'] ?? 0,
      isActive: json['isActive'] ?? true,
    );
  }
}
