import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/api_client.dart';

class CustomerModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String group;
  final double creditLimit;
  final double outstanding;
  final String notes;
  final int purchaseCount;
  final double totalPurchaseAmount;

  CustomerModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.group,
    required this.creditLimit,
    required this.outstanding,
    required this.notes,
    required this.purchaseCount,
    required this.totalPurchaseAmount,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      group: json['group'] ?? 'retail',
      creditLimit: (json['creditLimit'] ?? 0).toDouble(),
      outstanding: (json['outstanding'] ?? 0).toDouble(),
      notes: json['notes'] ?? '',
      purchaseCount: (json['purchaseCount'] ?? 0).toInt(),
      totalPurchaseAmount: (json['totalPurchaseAmount'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'group': group,
      'creditLimit': creditLimit,
      'outstanding': outstanding,
      'notes': notes,
      'purchaseCount': purchaseCount,
      'totalPurchaseAmount': totalPurchaseAmount,
    };
  }
}

class CustomerRepository {
  final _apiClient = locator<ApiClient>();

  Future<Map<String, dynamic>> getCustomers({
    String search = '',
    String group = '',
    int page = 1,
    int limit = 10,
  }) async {
    String query = '?page=$page&limit=$limit';
    if (search.isNotEmpty) query += '&search=${Uri.encodeComponent(search)}';
    if (group.isNotEmpty) query += '&group=$group';

    final response = await _apiClient.get('/customer/customers$query');
    if (response['success'] == true) {
      final List raw = response['data']['customers'] ?? [];
      final List<CustomerModel> customers =
          raw.map((e) => CustomerModel.fromJson(e)).toList();
      return {
        'customers': customers,
        'total': response['data']['total'] ?? 0,
        'totalPages': response['data']['totalPages'] ?? 1,
      };
    } else {
      throw Exception(response['message'] ?? 'Failed to load customers');
    }
  }

  Future<List<CustomerModel>> getAllCustomers() async {
    final response = await _apiClient.get('/customer/customers/all');
    if (response['success'] == true) {
      final List raw = response['data'] ?? [];
      return raw.map((e) => CustomerModel.fromJson(e)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to load all customers');
    }
  }

  Future<CustomerModel> createCustomer(Map<String, dynamic> data) async {
    final response = await _apiClient.post('/customer/customers', data);
    if (response['success'] == true) {
      return CustomerModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to create customer');
    }
  }

  Future<CustomerModel> updateCustomer(
      String id, Map<String, dynamic> data) async {
    final response = await _apiClient.put('/customer/customers/$id', data);
    if (response['success'] == true) {
      return CustomerModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to update customer');
    }
  }

  Future<void> deleteCustomer(String id) async {
    final response = await _apiClient.delete('/customer/customers/$id');
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Failed to delete customer');
    }
  }
}
