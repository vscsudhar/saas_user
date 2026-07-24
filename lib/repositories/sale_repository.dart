import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/api_client.dart';

// --- DATA MODELS ---

class SaleItemModel {
  final String productId;
  final String name;
  final String sku;
  final int quantity;
  final double price;
  final double tax;

  SaleItemModel({
    required this.productId,
    required this.name,
    required this.sku,
    required this.quantity,
    required this.price,
    this.tax = 0.0,
  });

  factory SaleItemModel.fromJson(Map<String, dynamic> json) {
    return SaleItemModel(
      productId: json['productId'] is Map
          ? json['productId']['_id'] ?? json['productId']['id'] ?? ''
          : json['productId'] ?? '',
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      quantity: (json['quantity'] ?? 0).toInt(),
      price: (json['price'] ?? 0).toDouble(),
      tax: (json['tax'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'sku': sku,
      'quantity': quantity,
      'price': price,
      'tax': tax,
    };
  }
}

class SplitPaymentModel {
  final String method;
  final double amount;

  SplitPaymentModel({
    required this.method,
    required this.amount,
  });

  factory SplitPaymentModel.fromJson(Map<String, dynamic> json) {
    return SplitPaymentModel(
      method: json['method'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'method': method,
      'amount': amount,
    };
  }
}

class SaleModel {
  final String id;
  final String invoiceNo;
  final String? customerId;
  final String customerName;
  final List<SaleItemModel> items;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final List<SplitPaymentModel> payments;
  final String status;
  final String performedByName;
  final DateTime createdAt;

  SaleModel({
    required this.id,
    required this.invoiceNo,
    this.customerId,
    required this.customerName,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.payments,
    required this.status,
    required this.performedByName,
    required this.createdAt,
  });

  factory SaleModel.fromJson(Map<String, dynamic> json) {
    final List rawItems = json['items'] ?? [];
    final List rawPayments = json['payments'] ?? [];

    return SaleModel(
      id: json['id'] ?? json['_id'] ?? '',
      invoiceNo: json['invoiceNo'] ?? '',
      customerId: json['customerId'] is Map
          ? json['customerId']['_id'] ?? json['customerId']['id']
          : json['customerId'],
      customerName: json['customerName'] ?? 'Walk-in Customer',
      items: rawItems.map((e) => SaleItemModel.fromJson(e)).toList(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      tax: (json['tax'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      payments: rawPayments.map((e) => SplitPaymentModel.fromJson(e)).toList(),
      status: json['status'] ?? 'completed',
      performedByName: json['performedBy'] is Map
          ? json['performedBy']['name'] ?? 'System'
          : 'System',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}

class HoldBillModel {
  final String id;
  final String? customerId;
  final String customerName;
  final List<SaleItemModel> items;
  final double discount;
  final String notes;
  final DateTime createdAt;

  HoldBillModel({
    required this.id,
    this.customerId,
    required this.customerName,
    required this.items,
    required this.discount,
    required this.notes,
    required this.createdAt,
  });

  factory HoldBillModel.fromJson(Map<String, dynamic> json) {
    final List rawItems = json['items'] ?? [];
    return HoldBillModel(
      id: json['id'] ?? json['_id'] ?? '',
      customerId: json['customerId'] is Map
          ? json['customerId']['_id'] ?? json['customerId']['id']
          : json['customerId'],
      customerName: json['customerName'] ?? 'Walk-in Customer',
      items: rawItems.map((e) => SaleItemModel.fromJson(e)).toList(),
      discount: (json['discount'] ?? 0).toDouble(),
      notes: json['notes'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}

// --- REPOSITORY IMPLEMENTATION ---

class SaleRepository {
  final _apiClient = locator<ApiClient>();

  // --- SALES INVOICES API ---

  Future<SaleModel> checkoutSale(Map<String, dynamic> saleData) async {
    final response = await _apiClient.post('/customer/sales', saleData);
    if (response['success'] == true) {
      return SaleModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Checkout failed');
    }
  }

  Future<Map<String, dynamic>> getSalesHistory({
    String search = '',
    String status = '',
    int page = 1,
    int limit = 10,
  }) async {
    String query = '?page=$page&limit=$limit';
    if (search.isNotEmpty) query += '&search=${Uri.encodeComponent(search)}';
    if (status.isNotEmpty) query += '&status=$status';

    final response = await _apiClient.get('/customer/sales$query');
    if (response['success'] == true) {
      final List raw = response['data']['sales'] ?? [];
      final List<SaleModel> sales =
          raw.map((e) => SaleModel.fromJson(e)).toList();
      return {
        'sales': sales,
        'total': response['data']['total'] ?? 0,
        'totalPages': response['data']['totalPages'] ?? 1,
      };
    } else {
      throw Exception(response['message'] ?? 'Failed to load sales history');
    }
  }

  Future<SaleModel> returnSale(String saleId) async {
    final response =
        await _apiClient.post('/customer/sales/$saleId/return', {});
    if (response['success'] == true) {
      return SaleModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to process return');
    }
  }

  Future<String> getHtmlInvoice(String saleId, String format) async {
    final response = await _apiClient
        .get('/customer/sales/$saleId/invoice/html?format=$format');
    // Note: If raw html is returned instead of JSON:
    // ApiClient parseResponse handles JSON. If the response contains html, let's assume we can fetch it.
    // Wait, ApiClient has a standard _parseResponse which decodes JSON:
    // Future<Map<String, dynamic>> _parseResponse(...)
    // If the endpoint is configured, let's verify if we can fetch raw text.
    // Wait, in our backend route we returned HTML directly.
    // If we callApiClient, it might crash on jsonDecode!
    // To make sure it doesn't crash, we can make the controller return JSON { success: true, html: "..." } instead,
    // OR we can make a custom fetch in our repo!
    // Returning JSON from controller is MUCH safer and guarantees the ApiClient won't throw parse errors!
    // Wait, did we return raw html in the controller?
    // Let's check getHtmlInvoice in customerSaleController.js:
    // `res.send(htmlTemplate)`
    // Ah! That returns raw html! To prevent ApiClient from crashing on jsonDecode, we can modify the controller
    // or parse the html using HTTP directly.
    // Wait! A standard way is to return JSON:
    // `res.status(200).json({ success: true, html: htmlTemplate })`
    // This is EXTREMELY safe and completely avoids client jsonDecode errors!
    // Let's change the controller to return JSON for invoice html!
    // Let's do that! It will save us any client parsing crashes!
    return response['html'] ?? '';
  }

  // --- HELD BILLS API ---

  Future<HoldBillModel> holdBill(Map<String, dynamic> holdData) async {
    final response = await _apiClient.post('/customer/sales/hold', holdData);
    if (response['success'] == true) {
      return HoldBillModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to hold bill');
    }
  }

  Future<List<HoldBillModel>> getHeldBills() async {
    final response = await _apiClient.get('/customer/sales/hold');
    if (response['success'] == true) {
      final List raw = response['data'] ?? [];
      return raw.map((e) => HoldBillModel.fromJson(e)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to load held bills');
    }
  }

  Future<void> deleteHeldBill(String id) async {
    final response = await _apiClient.delete('/customer/sales/hold/$id');
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Failed to delete held bill');
    }
  }
}
