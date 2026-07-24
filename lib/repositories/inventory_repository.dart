import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/api_client.dart';

// --- DATA MODELS ---

class CategoryModel {
  final String id;
  final String name;
  final String? parentCategoryId;
  final String? parentCategoryName;
  final String image;
  final String status;

  CategoryModel({
    required this.id,
    required this.name,
    this.parentCategoryId,
    this.parentCategoryName,
    required this.image,
    required this.status,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      parentCategoryId: json['parentCategory'] is Map
          ? json['parentCategory']['_id'] ?? json['parentCategory']['id']
          : json['parentCategory'],
      parentCategoryName:
          json['parentCategory'] is Map ? json['parentCategory']['name'] : null,
      image: json['image'] ?? '',
      status: json['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'parentCategory': parentCategoryId,
      'image': image,
      'status': status,
    };
  }
}

class RackModel {
  final String id;
  final String zone;
  final String shelf;
  final String bin;

  RackModel({
    required this.id,
    required this.zone,
    required this.shelf,
    required this.bin,
  });

  String get displayName => 'Zone $zone / Shelf $shelf / Bin $bin';
  String get shortName => '$zone-$shelf-$bin';

  factory RackModel.fromJson(Map<String, dynamic> json) {
    return RackModel(
      id: json['id'] ?? json['_id'] ?? '',
      zone: json['zone'] ?? '',
      shelf: json['shelf'] ?? '',
      bin: json['bin'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'zone': zone,
      'shelf': shelf,
      'bin': bin,
    };
  }
}

class ProductModel {
  final String id;
  final String name;
  final String sku;
  final String barcode;
  final String categoryId;
  final String categoryName;
  final double purchasePrice;
  final double sellingPrice;
  final double wholesalePrice;
  final double gst;
  final List<String> images;
  final String unit;
  final String? rackId;
  final RackModel? rack;
  final int stock;
  final int minStock;
  final int maxStock;

  ProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.barcode,
    required this.categoryId,
    required this.categoryName,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.wholesalePrice,
    required this.gst,
    required this.images,
    required this.unit,
    this.rackId,
    this.rack,
    required this.stock,
    required this.minStock,
    required this.maxStock,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      barcode: json['barcode'] ?? '',
      categoryId: json['category'] is Map
          ? json['category']['_id'] ?? json['category']['id'] ?? ''
          : json['category'] ?? '',
      categoryName: json['category'] is Map
          ? json['category']['name'] ?? 'General'
          : 'General',
      purchasePrice: (json['purchasePrice'] ?? 0).toDouble(),
      sellingPrice: (json['sellingPrice'] ?? 0).toDouble(),
      wholesalePrice: (json['wholesalePrice'] ?? 0).toDouble(),
      gst: (json['gst'] ?? 0).toDouble(),
      images: List<String>.from(json['images'] ?? []),
      unit: json['unit'] ?? 'pcs',
      rackId: json['rack'] is Map
          ? json['rack']['_id'] ?? json['rack']['id']
          : json['rack'],
      rack: json['rack'] is Map ? RackModel.fromJson(json['rack']) : null,
      stock: (json['stock'] ?? 0).toInt(),
      minStock: (json['minStock'] ?? 0).toInt(),
      maxStock: (json['maxStock'] ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'barcode': barcode,
      'category': categoryId,
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'wholesalePrice': wholesalePrice,
      'gst': gst,
      'images': images,
      'unit': unit,
      'rack': rackId,
      'stock': stock,
      'minStock': minStock,
      'maxStock': maxStock,
    };
  }
}

// --- REPOSITORY IMPLEMENTATION ---

class InventoryRepository {
  final _apiClient = locator<ApiClient>();

  // --- CATEGORIES API ---

  Future<Map<String, dynamic>> getCategories({
    String search = '',
    String status = '',
    String parentCategory = '',
    int page = 1,
    int limit = 10,
  }) async {
    String query = '?page=$page&limit=$limit';
    if (search.isNotEmpty) query += '&search=${Uri.encodeComponent(search)}';
    if (status.isNotEmpty) query += '&status=$status';
    if (parentCategory.isNotEmpty) query += '&parentCategory=$parentCategory';

    final response = await _apiClient.get('/customer/categories$query');
    if (response['success'] == true) {
      final List raw = response['data']['categories'] ?? [];
      final List<CategoryModel> categories =
          raw.map((e) => CategoryModel.fromJson(e)).toList();
      return {
        'categories': categories,
        'total': response['data']['total'] ?? 0,
        'totalPages': response['data']['totalPages'] ?? 1,
      };
    } else {
      throw Exception(response['message'] ?? 'Failed to load categories');
    }
  }

  Future<List<CategoryModel>> getAllCategories() async {
    final response = await _apiClient.get('/customer/categories/all');
    if (response['success'] == true) {
      final List raw = response['data'] ?? [];
      return raw.map((e) => CategoryModel.fromJson(e)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to load all categories');
    }
  }

  Future<CategoryModel> createCategory(Map<String, dynamic> data) async {
    final response = await _apiClient.post('/customer/categories', data);
    if (response['success'] == true) {
      return CategoryModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to create category');
    }
  }

  Future<CategoryModel> updateCategory(
      String id, Map<String, dynamic> data) async {
    final response = await _apiClient.put('/customer/categories/$id', data);
    if (response['success'] == true) {
      return CategoryModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to update category');
    }
  }

  Future<void> deleteCategory(String id) async {
    final response = await _apiClient.delete('/customer/categories/$id');
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Failed to delete category');
    }
  }

  // --- RACKS API ---

  Future<Map<String, dynamic>> getRacks({
    String search = '',
    int page = 1,
    int limit = 10,
  }) async {
    String query = '?page=$page&limit=$limit';
    if (search.isNotEmpty) query += '&search=${Uri.encodeComponent(search)}';

    final response = await _apiClient.get('/customer/racks$query');
    if (response['success'] == true) {
      final List raw = response['data']['racks'] ?? [];
      final List<RackModel> racks =
          raw.map((e) => RackModel.fromJson(e)).toList();
      return {
        'racks': racks,
        'total': response['data']['total'] ?? 0,
        'totalPages': response['data']['totalPages'] ?? 1,
      };
    } else {
      throw Exception(response['message'] ?? 'Failed to load racks');
    }
  }

  Future<List<RackModel>> getAllRacks() async {
    final response = await _apiClient.get('/customer/racks/all');
    if (response['success'] == true) {
      final List raw = response['data'] ?? [];
      return raw.map((e) => RackModel.fromJson(e)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to load all racks');
    }
  }

  Future<RackModel> createRack(Map<String, dynamic> data) async {
    final response = await _apiClient.post('/customer/racks', data);
    if (response['success'] == true) {
      return RackModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to create rack');
    }
  }

  Future<RackModel> updateRack(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.put('/customer/racks/$id', data);
    if (response['success'] == true) {
      return RackModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to update rack');
    }
  }

  Future<void> deleteRack(String id) async {
    final response = await _apiClient.delete('/customer/racks/$id');
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Failed to delete rack');
    }
  }

  // --- PRODUCTS API ---

  Future<Map<String, dynamic>> getProducts({
    String search = '',
    String category = '',
    String rack = '',
    bool lowStock = false,
    bool outOfStock = false,
    int page = 1,
    int limit = 10,
  }) async {
    String query = '?page=$page&limit=$limit';
    if (search.isNotEmpty) query += '&search=${Uri.encodeComponent(search)}';
    if (category.isNotEmpty) query += '&category=$category';
    if (rack.isNotEmpty) query += '&rack=$rack';
    if (lowStock) query += '&lowStock=true';
    if (outOfStock) query += '&outOfStock=true';

    final response = await _apiClient.get('/customer/products$query');
    if (response['success'] == true) {
      final List raw = response['data']['products'] ?? [];
      final List<ProductModel> products =
          raw.map((e) => ProductModel.fromJson(e)).toList();
      return {
        'products': products,
        'total': response['data']['total'] ?? 0,
        'totalPages': response['data']['totalPages'] ?? 1,
      };
    } else {
      throw Exception(response['message'] ?? 'Failed to load products');
    }
  }

  Future<ProductModel> getProductByBarcode(String barcode) async {
    final response =
        await _apiClient.get('/customer/products/barcode/$barcode');
    if (response['success'] == true) {
      return ProductModel.fromJson(response['data']);
    } else {
      throw Exception(
          response['message'] ?? 'No product found with this barcode.');
    }
  }

  Future<ProductModel> createProduct(Map<String, dynamic> data) async {
    final response = await _apiClient.post('/customer/products', data);
    if (response['success'] == true) {
      return ProductModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to create product');
    }
  }

  Future<ProductModel> updateProduct(
      String id, Map<String, dynamic> data) async {
    final response = await _apiClient.put('/customer/products/$id', data);
    if (response['success'] == true) {
      return ProductModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to update product');
    }
  }

  Future<ProductModel> assignRackToProduct(String id, String? rackId) async {
    final response = await _apiClient
        .put('/customer/products/$id/assign-rack', {'rackId': rackId});
    if (response['success'] == true) {
      return ProductModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to assign rack');
    }
  }

  Future<void> deleteProduct(String id) async {
    final response = await _apiClient.delete('/customer/products/$id');
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Failed to delete product');
    }
  }

  // --- STOCK TRANSACTIONS API ---

  Future<Map<String, dynamic>> getStockLedger({
    String search = '',
    String type = '',
    int page = 1,
    int limit = 10,
  }) async {
    String query = '?page=$page&limit=$limit';
    if (search.isNotEmpty) query += '&search=${Uri.encodeComponent(search)}';
    if (type.isNotEmpty) query += '&type=$type';

    final response = await _apiClient.get('/customer/stock/ledger$query');
    if (response['success'] == true) {
      final List raw = response['data']['transactions'] ?? [];
      final List<StockTransactionModel> transactions =
          raw.map((e) => StockTransactionModel.fromJson(e)).toList();
      return {
        'transactions': transactions,
        'total': response['data']['total'] ?? 0,
        'totalPages': response['data']['totalPages'] ?? 1,
      };
    } else {
      throw Exception(response['message'] ?? 'Failed to load stock ledger');
    }
  }

  Future<StockTransactionModel> createStockTransaction(
      Map<String, dynamic> txData) async {
    final response =
        await _apiClient.post('/customer/stock/transaction', txData);
    if (response['success'] == true) {
      return StockTransactionModel.fromJson(response['data']);
    } else {
      throw Exception(
          response['message'] ?? 'Failed to complete stock transaction');
    }
  }
}

class StockTransactionModel {
  final String id;
  final String productId;
  final String productName;
  final String productSku;
  final String productUnit;
  final String type;
  final int quantity;
  final RackModel? fromRack;
  final RackModel? toRack;
  final String reason;
  final String performedByName;
  final String performedByEmail;
  final String notes;
  final DateTime createdAt;

  StockTransactionModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productSku,
    required this.productUnit,
    required this.type,
    required this.quantity,
    this.fromRack,
    this.toRack,
    required this.reason,
    required this.performedByName,
    required this.performedByEmail,
    required this.notes,
    required this.createdAt,
  });

  factory StockTransactionModel.fromJson(Map<String, dynamic> json) {
    return StockTransactionModel(
      id: json['id'] ?? json['_id'] ?? '',
      productId: json['productId'] is Map
          ? json['productId']['_id'] ?? json['productId']['id'] ?? ''
          : json['productId'] ?? '',
      productName: json['productId'] is Map
          ? json['productId']['name'] ?? ''
          : 'Deleted Product',
      productSku:
          json['productId'] is Map ? json['productId']['sku'] ?? '' : '',
      productUnit:
          json['productId'] is Map ? json['productId']['unit'] ?? 'pcs' : 'pcs',
      type: json['type'] ?? '',
      quantity: (json['quantity'] ?? 0).toInt(),
      fromRack: json['fromRack'] != null && json['fromRack'] is Map
          ? RackModel.fromJson(json['fromRack'])
          : null,
      toRack: json['toRack'] != null && json['toRack'] is Map
          ? RackModel.fromJson(json['toRack'])
          : null,
      reason: json['reason'] ?? '',
      performedByName: json['performedBy'] is Map
          ? json['performedBy']['name'] ?? 'System'
          : 'System',
      performedByEmail:
          json['performedBy'] is Map ? json['performedBy']['email'] ?? '' : '',
      notes: json['notes'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
