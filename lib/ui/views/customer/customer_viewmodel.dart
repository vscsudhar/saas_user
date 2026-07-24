import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/repositories/customer_repository.dart';
import 'package:stacked_services/stacked_services.dart';

class CustomerViewModel extends BaseViewModel {
  final _customerRepo = locator<CustomerRepository>();
  final _dialogService = locator<DialogService>();

  List<CustomerModel> _customers = [];
  List<CustomerModel> get customers => _customers;

  int _page = 1;
  int _totalPages = 1;
  int _total = 0;
  int get page => _page;
  int get totalPages => _totalPages;
  int get total => _total;

  String _search = '';
  String get search => _search;

  String _groupFilter = '';
  String get groupFilter => _groupFilter;

  // --- STATS OVERVIEW ---
  int totalCustomersCount = 0;
  double totalOutstandingReceivables = 0.0;
  int retailCustomersCount = 0;
  int wholesaleCustomersCount = 0;
  int vipCustomersCount = 0;

  Future<void> init() async {
    setBusy(true);
    await Future.wait([
      fetchCustomers(),
      calculateStats(),
    ]);
    setBusy(false);
  }

  Future<void> calculateStats() async {
    try {
      final allClients = await _customerRepo.getAllCustomers();
      totalCustomersCount = allClients.length;

      double outstandingSum = 0.0;
      int retail = 0;
      int wholesale = 0;
      int vip = 0;

      for (var client in allClients) {
        outstandingSum += client.outstanding;
        if (client.group == 'retail') retail++;
        if (client.group == 'wholesale') wholesale++;
        if (client.group == 'vip') vip++;
      }

      totalOutstandingReceivables = outstandingSum;
      retailCustomersCount = retail;
      wholesaleCustomersCount = wholesale;
      vipCustomersCount = vip;
      notifyListeners();
    } catch (_) {
      // Handle silently
    }
  }

  Future<void> fetchCustomers() async {
    try {
      final res = await _customerRepo.getCustomers(
        search: _search,
        group: _groupFilter,
        page: _page,
        limit: 10,
      );
      _customers = res['customers'] ?? [];
      _total = res['total'] ?? 0;
      _totalPages = res['totalPages'] ?? 1;
      notifyListeners();
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Loading Customers',
        description: e.toString(),
      );
    }
  }

  void setSearch(String val) {
    _search = val;
    _page = 1;
    fetchCustomers();
  }

  void setGroupFilter(String val) {
    _groupFilter = val;
    _page = 1;
    fetchCustomers();
  }

  void resetFilters() {
    _search = '';
    _groupFilter = '';
    _page = 1;
    fetchCustomers();
  }

  Future<void> changePage(int offset) async {
    int next = _page + offset;
    if (next >= 1 && next <= _totalPages) {
      _page = next;
      notifyListeners();
      setBusy(true);
      await fetchCustomers();
      setBusy(false);
    }
  }

  Future<void> saveCustomer({
    String? id,
    required String name,
    required String phone,
    required String email,
    required String group,
    required double creditLimit,
    required String notes,
  }) async {
    setBusy(true);
    try {
      final customerData = {
        'name': name,
        'phone': phone,
        'email': email,
        'group': group,
        'creditLimit': creditLimit,
        'notes': notes,
      };

      if (id != null) {
        await _customerRepo.updateCustomer(id, customerData);
      } else {
        await _customerRepo.createCustomer(customerData);
      }

      await Future.wait([
        fetchCustomers(),
        calculateStats(),
      ]);
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Saving Customer',
        description: e.toString(),
      );
      rethrow;
    } finally {
      setBusy(false);
    }
  }

  Future<void> deleteCustomer(String id) async {
    setBusy(true);
    try {
      await _customerRepo.deleteCustomer(id);
      await Future.wait([
        fetchCustomers(),
        calculateStats(),
      ]);
    } catch (e) {
      _dialogService.showDialog(
        title: 'Error Deleting Customer',
        description: e.toString().replaceAll('Exception:', '').trim(),
      );
    } finally {
      setBusy(false);
    }
  }
}
