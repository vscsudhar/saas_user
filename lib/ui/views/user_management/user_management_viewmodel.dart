import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/auth_service.dart';
import 'package:saas_user/repositories/user_repository.dart';
import 'package:stacked_services/stacked_services.dart';

class UserManagementViewModel extends BaseViewModel {
  final _userRepository = locator<UserRepository>();
  final _authService = locator<AuthService>();
  final _dialogService = locator<DialogService>();

  List<CompanyUser> _users = [];
  List<CompanyUser> get users => _users;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String _roleFilter = '';
  String get roleFilter => _roleFilter;

  int _currentPage = 1;
  int get currentPage => _currentPage;

  int _totalPages = 1;
  int get totalPages => _totalPages;

  int _totalUsers = 0;
  int get totalUsers => _totalUsers;

  String? errorMessage;

  bool get isAdmin => _authService.currentUser?.role == 'admin';

  Future<void> init() async {
    await fetchUsers();
  }

  Future<void> fetchUsers() async {
    setBusy(true);
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _userRepository.getUsers(
        search: _searchQuery,
        role: _roleFilter,
        page: _currentPage,
        limit: 8,
      );

      _users = result['users'];
      _totalUsers = result['total'];
      _currentPage = result['page'];
      _totalPages = result['totalPages'];
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  void updateSearchQuery(String value) {
    _searchQuery = value;
    _currentPage = 1;
    fetchUsers();
  }

  void updateRoleFilter(String value) {
    _roleFilter = value;
    _currentPage = 1;
    fetchUsers();
  }

  void nextPage() {
    if (_currentPage < _totalPages) {
      _currentPage++;
      fetchUsers();
    }
  }

  void previousPage() {
    if (_currentPage > 1) {
      _currentPage--;
      fetchUsers();
    }
  }

  Future<void> createUser(String name, String email, String password,
      String role, List<String> permissions) async {
    setBusy(true);
    try {
      await _userRepository.createUser({
        'name': name,
        'email': email,
        'password': password,
        'role': role,
        'permissions': permissions,
      });
      await fetchUsers();
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      setBusy(false);
      rethrow;
    }
  }

  Future<void> updateUser(String id, String name, String email, String role,
      List<String> permissions, String status) async {
    setBusy(true);
    try {
      await _userRepository.updateUser(id, {
        'name': name,
        'email': email,
        'role': role,
        'permissions': permissions,
        'status': status,
      });
      await fetchUsers();
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      setBusy(false);
      rethrow;
    }
  }

  Future<void> deleteUser(String id) async {
    final confirmation = await _dialogService.showConfirmationDialog(
      title: 'Delete User',
      description:
          'Are you sure you want to delete this user? This action cannot be undone.',
      confirmationTitle: 'DELETE',
      cancelTitle: 'CANCEL',
    );

    if (confirmation?.confirmed == true) {
      setBusy(true);
      try {
        await _userRepository.deleteUser(id);
        _currentPage = 1;
        await fetchUsers();
      } catch (e) {
        _dialogService.showDialog(
          title: 'Error',
          description: e.toString().replaceAll('Exception: ', ''),
        );
        setBusy(false);
      }
    }
  }
}
