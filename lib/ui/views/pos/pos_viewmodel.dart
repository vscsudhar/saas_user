import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/repositories/inventory_repository.dart';
import 'package:saas_user/repositories/customer_repository.dart';
import 'package:saas_user/repositories/sale_repository.dart';
import 'package:stacked_services/stacked_services.dart';

class PosViewModel extends BaseViewModel {
  final _inventoryRepo = locator<InventoryRepository>();
  final _customerRepo = locator<CustomerRepository>();
  final _saleRepo = locator<SaleRepository>();
  final _dialogService = locator<DialogService>();

  List<ProductModel> _allProducts = [];
  List<ProductModel> get products {
    return _allProducts.where((p) {
      final matchesSearch =
          p.name.toLowerCase().contains(_search.toLowerCase()) ||
              p.sku.toLowerCase().contains(_search.toLowerCase()) ||
              p.barcode.toLowerCase().contains(_search.toLowerCase());
      final matchesCategory =
          _selectedCategoryId.isEmpty || p.categoryId == _selectedCategoryId;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  List<CustomerModel> _customers = [];
  List<CustomerModel> get customers => _customers;

  List<CategoryModel> _categories = [];
  List<CategoryModel> get categories => _categories;

  CustomerModel? _selectedCustomer;
  CustomerModel? get selectedCustomer => _selectedCustomer;

  String _search = '';
  String get search => _search;

  String _selectedCategoryId = '';
  String get selectedCategoryId => _selectedCategoryId;

  // --- CART STATE ---
  final List<Map<String, dynamic>> _cart = [];
  List<Map<String, dynamic>> get cart => _cart;

  double _discount = 0.0;
  double get discount => _discount;

  String _discountType = 'fixed'; // 'fixed' or 'percent'
  String get discountType => _discountType;

  String _couponCode = '';
  String get couponCode => _couponCode;

  final double _taxRate = 0.05; // 5% GST tax rate
  double get taxRate => _taxRate;

  // --- CART COMPUTED GETTERS ---
  double get subtotal {
    double sum = 0.0;
    for (var item in _cart) {
      final ProductModel p = item['product'];
      final int qty = item['quantity'];
      sum += p.sellingPrice * qty;
    }
    return sum;
  }

  double get discountAmount {
    if (_discountType == 'percent') {
      return subtotal * _discount / 100;
    }
    return _discount;
  }

  double get taxAmount {
    return (subtotal - discountAmount) * _taxRate;
  }

  double get total {
    final t = subtotal - discountAmount + taxAmount;
    return t > 0 ? t : 0.0;
  }

  String _printerConnectionType = 'Bluetooth'; // 'Wired', 'Bluetooth', or 'None'
  String get printerConnectionType => _printerConnectionType;

  void setPrinterConnectionType(String type) {
    _printerConnectionType = type;
    notifyListeners();
  }

  Future<void> init() async {
    setBusy(true);
    await Future.wait([
      _loadProducts(),
      _loadCustomers(),
      _loadCategories(),
    ]);
    setBusy(false);
  }

  Future<void> _loadProducts() async {
    try {
      final res = await _inventoryRepo.getProducts(page: 1, limit: 100);
      _allProducts = List<ProductModel>.from(res['products'] ?? []);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _loadCustomers() async {
    try {
      _customers = await _customerRepo.getAllCustomers();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _loadCategories() async {
    try {
      _categories = await _inventoryRepo.getAllCategories();
      notifyListeners();
    } catch (_) {}
  }

  void setSearch(String val) {
    _search = val;
    notifyListeners();
  }

  void setCategoryFilter(String categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void selectCustomer(CustomerModel? customer) {
    _selectedCustomer = customer;
    notifyListeners();
  }

  // --- CART MANAGEMENT ACTIONS ---

  void addToCart(ProductModel product) {
    if (product.stock <= 0) {
      _dialogService.showDialog(
        title: 'Out of Stock',
        description:
            'Cannot add product "${product.name}" since stock balance is 0.',
      );
      return;
    }

    final existingIndex =
        _cart.indexWhere((item) => item['product'].id == product.id);
    if (existingIndex >= 0) {
      final int currentQty = _cart[existingIndex]['quantity'];
      if (currentQty + 1 > product.stock) {
        _dialogService.showDialog(
          title: 'Stock Limit Reached',
          description:
              'Only ${product.stock} units are available in inventory for "${product.name}".',
        );
        return;
      }
      _cart[existingIndex]['quantity'] = currentQty + 1;
    } else {
      _cart.add({
        'product': product,
        'quantity': 1,
      });
    }
    notifyListeners();
  }

  void updateQuantity(String productId, int delta) {
    final index = _cart.indexWhere((item) => item['product'].id == productId);
    if (index >= 0) {
      final int currentQty = _cart[index]['quantity'];
      final ProductModel p = _cart[index]['product'];
      final int nextQty = currentQty + delta;

      if (nextQty <= 0) {
        _cart.removeAt(index);
      } else {
        if (nextQty > p.stock) {
          _dialogService.showDialog(
            title: 'Stock Limit Reached',
            description:
                'Only ${p.stock} units are available in inventory for "${p.name}".',
          );
          return;
        }
        _cart[index]['quantity'] = nextQty;
      }
      notifyListeners();
    }
  }

  void removeFromCart(String productId) {
    _cart.removeWhere((item) => item['product'].id == productId);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _discount = 0.0;
    _discountType = 'fixed';
    _couponCode = '';
    _selectedCustomer = null;
    notifyListeners();
  }

  void applyDiscount(double val, String type) {
    _discount = val;
    _discountType = type;
    _couponCode = '';
    notifyListeners();
  }

  void applyCoupon(String code) {
    final upperCode = code.toUpperCase().trim();
    if (upperCode == 'WELCOME10') {
      _discount = 10.0;
      _discountType = 'percent';
      _couponCode = upperCode;
      notifyListeners();
    } else if (upperCode == 'SUPER5') {
      _discount = 5.0;
      _discountType = 'fixed';
      _couponCode = upperCode;
      notifyListeners();
    } else {
      _dialogService.showDialog(
        title: 'Invalid Coupon Code',
        description: 'The coupon code "$code" was not found or is expired.',
      );
    }
  }

  // --- BARCODE SEARCH ---
  Future<void> handleBarcodeScan(String barcode) async {
    final barcodeVal = barcode.trim();
    if (barcodeVal.isEmpty) return;

    final foundProduct = _allProducts.firstWhere(
      (p) => p.barcode == barcodeVal,
      orElse: () => _allProducts.firstWhere(
        (p) => p.sku.toLowerCase() == barcodeVal.toLowerCase(),
        orElse: () => ProductModel(
          id: '',
          name: '',
          sku: '',
          barcode: '',
          purchasePrice: 0,
          sellingPrice: 0,
          wholesalePrice: 0,
          gst: 0,
          images: const [],
          unit: '',
          minStock: 0,
          maxStock: 0,
          stock: 0,
          categoryId: '',
          categoryName: '',
        ),
      ),
    );

    if (foundProduct.id.isNotEmpty) {
      addToCart(foundProduct);
    } else {
      // API search backup
      try {
        final prod = await _inventoryRepo.getProductByBarcode(barcodeVal);
        addToCart(prod);
      } catch (_) {
        _dialogService.showDialog(
          title: 'Product Not Found',
          description:
              'No product matched the scanned barcode/SKU: "$barcodeVal".',
        );
      }
    }
  }

  // --- DRAFTS / HOLD BILLS ---

  Future<void> holdCurrentBill(String notes) async {
    if (_cart.isEmpty) return;
    setBusy(true);

    try {
      final holdData = {
        'customerId': _selectedCustomer?.id,
        'customerName': _selectedCustomer?.name ?? 'Walk-in Customer',
        'items': _cart.map((item) {
          final ProductModel p = item['product'];
          return {
            'productId': p.id,
            'name': p.name,
            'sku': p.sku,
            'quantity': item['quantity'],
            'price': p.sellingPrice,
          };
        }).toList(),
        'discount': discountAmount,
        'notes': notes,
      };

      await _saleRepo.holdBill(holdData);
      clearCart();
    } catch (e) {
      _dialogService.showDialog(
          title: 'Hold Failed', description: e.toString());
    } finally {
      setBusy(false);
    }
  }

  void resumeBillDraft(HoldBillModel heldBill) {
    clearCart();
    // Re-associate customer if exists
    if (heldBill.customerId != null) {
      final match = _customers.firstWhere(
        (c) => c.id == heldBill.customerId,
        orElse: () => CustomerModel(
            id: '',
            name: heldBill.customerName,
            phone: '',
            email: '',
            group: 'retail',
            creditLimit: 0,
            outstanding: 0,
            notes: '',
            purchaseCount: 0,
            totalPurchaseAmount: 0),
      );
      if (match.id.isNotEmpty) {
        _selectedCustomer = match;
      }
    }

    // Populate cart items
    for (var item in heldBill.items) {
      final matchProd = _allProducts.firstWhere(
        (p) => p.id == item.productId,
        orElse: () => ProductModel(
          id: item.productId,
          name: item.name,
          sku: item.sku,
          barcode: '',
          purchasePrice: 0,
          sellingPrice: item.price,
          wholesalePrice: 0,
          gst: 0,
          images: const [],
          unit: 'pcs',
          minStock: 0,
          maxStock: 0,
          stock: item.quantity + 5, // mock stock cushion
          categoryId: '',
          categoryName: '',
        ),
      );
      _cart.add({
        'product': matchProd,
        'quantity': item.quantity,
      });
    }

    _discount = heldBill.discount;
    _discountType = 'fixed';
    notifyListeners();
  }

  // --- FINAL CHECKOUT PROCESS ---

  Future<SaleModel> processCheckout(List<Map<String, dynamic>> payments) async {
    final saleData = {
      'customerId': _selectedCustomer?.id,
      'items': _cart.map((item) {
        final ProductModel p = item['product'];
        return {
          'productId': p.id,
          'name': p.name,
          'sku': p.sku,
          'quantity': item['quantity'],
          'price': p.sellingPrice,
          'tax': p.sellingPrice * _taxRate,
        };
      }).toList(),
      'subtotal': subtotal,
      'discount': discountAmount,
      'tax': taxAmount,
      'total': total,
      'payments': payments,
    };

    final saleInvoice = await _saleRepo.checkoutSale(saleData);

    // Sync current product stock levels locally
    await _loadProducts();

    clearCart();
    return saleInvoice;
  }

  Future<void> quickCreateCustomer(
      String name, String phone, String group) async {
    try {
      final newCust = await _customerRepo.createCustomer({
        'name': name,
        'phone': phone,
        'group': group,
        'creditLimit': 1000.0, // default limit
      });
      await _loadCustomers();
      _selectedCustomer = _customers.firstWhere((c) => c.id == newCust.id);
      notifyListeners();
    } catch (e) {
      _dialogService.showDialog(
          title: 'Quick Register Failed', description: e.toString());
    }
  }
}
