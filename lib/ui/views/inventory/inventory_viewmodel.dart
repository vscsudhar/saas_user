import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/repositories/inventory_repository.dart';
import 'package:stacked_services/stacked_services.dart';

import 'package:saas_user/services/auth_service.dart';

class InventoryViewModel extends BaseViewModel {
  final _inventoryRepo = locator<InventoryRepository>();
  final _dialogService = locator<DialogService>();
  final _authService = locator<AuthService>();

  bool get isFreePlan =>
      _authService.currentCompany?.subscriptionType == 'free';
  int get productLimit => _authService.currentCompany?.productLimit ?? 10;

  // --- TAB CONTROLLER INDEX ---
  int _activeTabIndex = 0;
  int get activeTabIndex => _activeTabIndex;

  void setActiveTab(int index) {
    _activeTabIndex = index;
    notifyListeners();
  }

  // --- PRODUCTS DATA ---
  List<ProductModel> _products = [];
  List<ProductModel> get products => _products;

  int _productPage = 1;
  int _productTotalPages = 1;
  int _productTotal = 0;
  int get productPage => _productPage;
  int get productTotalPages => _productTotalPages;
  int get productTotal => _productTotal;

  String _productSearch = '';
  String get productSearch => _productSearch;

  String _selectedCategoryFilter = '';
  String get selectedCategoryFilter => _selectedCategoryFilter;

  String _selectedRackFilter = '';
  String get selectedRackFilter => _selectedRackFilter;

  bool _lowStockFilter = false;
  bool get lowStockFilter => _lowStockFilter;

  bool _outOfStockFilter = false;
  bool get outOfStockFilter => _outOfStockFilter;

  // --- CATEGORIES DATA ---
  List<CategoryModel> _categories = [];
  List<CategoryModel> get categories => _categories;

  int _categoryPage = 1;
  int _categoryTotalPages = 1;
  int _categoryTotal = 0;
  int get categoryPage => _categoryPage;
  int get categoryTotalPages => _categoryTotalPages;
  int get categoryTotal => _categoryTotal;

  String _categorySearch = '';
  String get categorySearch => _categorySearch;

  // --- RACKS DATA ---
  List<RackModel> _racks = [];
  List<RackModel> get racks => _racks;

  int _rackPage = 1;
  int _rackTotalPages = 1;
  int _rackTotal = 0;
  int get rackPage => _rackPage;
  int get rackTotalPages => _rackTotalPages;
  int get rackTotal => _rackTotal;

  String _rackSearch = '';
  String get rackSearch => _rackSearch;

  // --- STATS OVERVIEW ---
  int totalProductsCount = 0;
  int lowStockCount = 0;
  int outOfStockCount = 0;
  int totalCategoriesCount = 0;
  int totalRacksCount = 0;

  // --- LISTS FOR SELECT DROPDOWNS ---
  List<CategoryModel> allDropdownCategories = [];
  List<RackModel> allDropdownRacks = [];

  // --- INITIALIZATION ---
  Future<void> init() async {
    setBusy(true);
    await Future.wait([
      fetchProducts(),
      fetchCategories(),
      fetchRacks(),
      loadDropdownData(),
      calculateStats(),
    ]);
    setBusy(false);
  }

  Future<void> loadDropdownData() async {
    try {
      allDropdownCategories = await _inventoryRepo.getAllCategories();
      allDropdownRacks = await _inventoryRepo.getAllRacks();
    } catch (e) {
      // Handle silently or logs
    }
  }

  Future<void> calculateStats() async {
    try {
      // Fetch stats counts from backend or local list count
      final lowStockRes =
          await _inventoryRepo.getProducts(lowStock: true, limit: 1);
      final outStockRes =
          await _inventoryRepo.getProducts(outOfStock: true, limit: 1);
      final productsRes = await _inventoryRepo.getProducts(limit: 1);

      totalProductsCount = productsRes['total'] ?? 0;
      lowStockCount = lowStockRes['total'] ?? 0;
      outOfStockCount = outStockRes['total'] ?? 0;
      totalCategoriesCount = allDropdownCategories.length;
      totalRacksCount = allDropdownRacks.length;
    } catch (e) {
      // Handle silently
    }
  }

  // --- PRODUCTS ACTIONS ---

  Future<void> fetchProducts() async {
    try {
      final res = await _inventoryRepo.getProducts(
        search: _productSearch,
        category: _selectedCategoryFilter,
        rack: _selectedRackFilter,
        lowStock: _lowStockFilter,
        outOfStock: _outOfStockFilter,
        page: _productPage,
        limit: 10,
      );
      _products = res['products'] ?? [];
      _productTotal = res['total'] ?? 0;
      _productTotalPages = res['totalPages'] ?? 1;
      notifyListeners();
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Loading Products',
        description: e.toString(),
      );
    }
  }

  void setProductSearch(String val) {
    _productSearch = val;
    _productPage = 1;
    fetchProducts();
  }

  void setCategoryFilter(String val) {
    _selectedCategoryFilter = val;
    _productPage = 1;
    fetchProducts();
  }

  void setRackFilter(String val) {
    _selectedRackFilter = val;
    _productPage = 1;
    fetchProducts();
  }

  void toggleLowStockFilter() {
    _lowStockFilter = !_lowStockFilter;
    if (_lowStockFilter) {
      _outOfStockFilter = false; // Mutually exclusive filtering
    }
    _productPage = 1;
    fetchProducts();
  }

  void toggleOutOfStockFilter() {
    _outOfStockFilter = !_outOfStockFilter;
    if (_outOfStockFilter) {
      _lowStockFilter = false; // Mutually exclusive filtering
    }
    _productPage = 1;
    fetchProducts();
  }

  void resetProductFilters() {
    _productSearch = '';
    _selectedCategoryFilter = '';
    _selectedRackFilter = '';
    _lowStockFilter = false;
    _outOfStockFilter = false;
    _productPage = 1;
    fetchProducts();
  }

  Future<void> changeProductPage(int offset) async {
    int next = _productPage + offset;
    if (next >= 1 && next <= _productTotalPages) {
      _productPage = next;
      notifyListeners();
      setBusy(true);
      await fetchProducts();
      setBusy(false);
    }
  }

  Future<void> saveProduct({
    String? id,
    required String name,
    required String sku,
    required String barcode,
    required String categoryId,
    required double purchasePrice,
    required double sellingPrice,
    required double wholesalePrice,
    required double gst,
    required String unit,
    String? rackId,
    required int stock,
    required int minStock,
    required int maxStock,
    List<String>? images,
  }) async {
    setBusy(true);
    try {
      final productData = {
        'name': name,
        'sku': sku,
        'barcode': barcode,
        'category': categoryId,
        'purchasePrice': purchasePrice,
        'sellingPrice': sellingPrice,
        'wholesalePrice': wholesalePrice,
        'gst': gst,
        'unit': unit,
        'rack': rackId?.isEmpty == true ? null : rackId,
        'stock': stock,
        'minStock': minStock,
        'maxStock': maxStock,
        'images': images ?? [],
      };

      if (id != null) {
        await _inventoryRepo.updateProduct(id, productData);
      } else {
        await _inventoryRepo.createProduct(productData);
      }

      await Future.wait([
        fetchProducts(),
        loadDropdownData(),
        calculateStats(),
      ]);
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Saving Product',
        description: e.toString(),
      );
      rethrow;
    } finally {
      setBusy(false);
    }
  }

  Future<void> deleteProduct(String id) async {
    setBusy(true);
    try {
      await _inventoryRepo.deleteProduct(id);
      await Future.wait([
        fetchProducts(),
        calculateStats(),
      ]);
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Deleting Product',
        description: e.toString(),
      );
    } finally {
      setBusy(false);
    }
  }

  Future<void> assignProductRack(String productId, String? rackId) async {
    setBusy(true);
    try {
      await _inventoryRepo.assignRackToProduct(productId, rackId);
      await fetchProducts();
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Assigning Rack',
        description: e.toString(),
      );
    } finally {
      setBusy(false);
    }
  }

  Future<ProductModel?> searchProductByBarcode(String barcode) async {
    setBusy(true);
    try {
      final prod = await _inventoryRepo.getProductByBarcode(barcode);
      return prod;
    } catch (e) {
      _dialogService.showDialog(
        title: 'Barcode Scan Failed',
        description: e.toString(),
      );
      return null;
    } finally {
      setBusy(false);
    }
  }

  // --- CATEGORIES ACTIONS ---

  Future<void> fetchCategories() async {
    try {
      final res = await _inventoryRepo.getCategories(
        search: _categorySearch,
        page: _categoryPage,
        limit: 10,
      );
      _categories = res['categories'] ?? [];
      _categoryTotal = res['total'] ?? 0;
      _categoryTotalPages = res['totalPages'] ?? 1;
      notifyListeners();
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Loading Categories',
        description: e.toString(),
      );
    }
  }

  void setCategorySearch(String val) {
    _categorySearch = val;
    _categoryPage = 1;
    fetchCategories();
  }

  Future<void> changeCategoryPage(int offset) async {
    int next = _categoryPage + offset;
    if (next >= 1 && next <= _categoryTotalPages) {
      _categoryPage = next;
      notifyListeners();
      setBusy(true);
      await fetchCategories();
      setBusy(false);
    }
  }

  Future<void> saveCategory({
    String? id,
    required String name,
    String? parentCategoryId,
    required String image,
    required String status,
  }) async {
    setBusy(true);
    try {
      final categoryData = {
        'name': name,
        'parentCategory':
            parentCategoryId?.isEmpty == true ? null : parentCategoryId,
        'image': image,
        'status': status,
      };

      if (id != null) {
        await _inventoryRepo.updateCategory(id, categoryData);
      } else {
        await _inventoryRepo.createCategory(categoryData);
      }

      await Future.wait([
        fetchCategories(),
        loadDropdownData(),
        calculateStats(),
      ]);
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Saving Category',
        description: e.toString(),
      );
      rethrow;
    } finally {
      setBusy(false);
    }
  }

  Future<void> deleteCategory(String id) async {
    setBusy(true);
    try {
      await _inventoryRepo.deleteCategory(id);
      await Future.wait([
        fetchCategories(),
        loadDropdownData(),
        calculateStats(),
      ]);
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Deleting Category',
        description: e.toString(),
      );
    } finally {
      setBusy(false);
    }
  }

  // --- RACKS ACTIONS ---

  Future<void> fetchRacks() async {
    try {
      final res = await _inventoryRepo.getRacks(
        search: _rackSearch,
        page: _rackPage,
        limit: 10,
      );
      _racks = res['racks'] ?? [];
      _rackTotal = res['total'] ?? 0;
      _rackTotalPages = res['totalPages'] ?? 1;
      notifyListeners();
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Loading Racks',
        description: e.toString(),
      );
    }
  }

  void setRackSearch(String val) {
    _rackSearch = val;
    _rackPage = 1;
    fetchRacks();
  }

  Future<void> changeRackPage(int offset) async {
    int next = _rackPage + offset;
    if (next >= 1 && next <= _rackTotalPages) {
      _rackPage = next;
      notifyListeners();
      setBusy(true);
      await fetchRacks();
      setBusy(false);
    }
  }

  Future<void> saveRack({
    String? id,
    required String zone,
    required String shelf,
    required String bin,
  }) async {
    setBusy(true);
    try {
      final rackData = {
        'zone': zone,
        'shelf': shelf,
        'bin': bin,
      };

      if (id != null) {
        await _inventoryRepo.updateRack(id, rackData);
      } else {
        await _inventoryRepo.createRack(rackData);
      }

      await Future.wait([
        fetchRacks(),
        loadDropdownData(),
        calculateStats(),
      ]);
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Saving Rack Storage',
        description: e.toString(),
      );
      rethrow;
    } finally {
      setBusy(false);
    }
  }

  Future<void> deleteRack(String id) async {
    setBusy(true);
    try {
      await _inventoryRepo.deleteRack(id);
      await Future.wait([
        fetchRacks(),
        loadDropdownData(),
        calculateStats(),
      ]);
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Deleting Rack',
        description: e.toString(),
      );
    } finally {
      setBusy(false);
    }
  }

  // --- STOCK LEDGER ACTIONS ---

  Future<Map<String, dynamic>> fetchLedgerDirect(
      String search, String type, int page) async {
    try {
      return await _inventoryRepo.getStockLedger(
        search: search,
        type: type,
        page: page,
        limit: 10,
      );
    } catch (e) {
      return {
        'transactions': <StockTransactionModel>[],
        'total': 0,
        'totalPages': 1,
      };
    }
  }

  Future<void> processStockTransaction(Map<String, dynamic> txData) async {
    setBusy(true);
    try {
      await _inventoryRepo.createStockTransaction(txData);
      // Reload stats and products lists
      await Future.wait([
        fetchProducts(),
        calculateStats(),
      ]);
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Processing Stock Action',
        description: e.toString(),
      );
      rethrow;
    } finally {
      setBusy(false);
    }
  }
}
