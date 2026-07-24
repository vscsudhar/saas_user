import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:saas_user/services/auth_service.dart';
import 'user_management_viewmodel.dart';

class UserManagementView extends StackedView<UserManagementViewModel> {
  const UserManagementView({Key? key}) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    UserManagementViewModel viewModel,
    Widget? child,
  ) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 750;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'User Management',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total Company Accounts: ${viewModel.totalUsers}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
              if (viewModel.isAdmin)
                ElevatedButton.icon(
                  onPressed: () => _showAddUserDialog(context, viewModel),
                  icon: const Icon(Icons.add),
                  label: const Text('Add User'),
                ),
            ],
          ),
          const SizedBox(height: 24),

          // Filters row
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search by name or email...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: viewModel.updateSearchQuery,
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 160,
                child: DropdownButtonFormField<String>(
                  initialValue: viewModel.roleFilter,
                  decoration: const InputDecoration(
                    labelText: 'Role',
                    prefixIcon: Icon(Icons.filter_list),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: '',
                        child: Text('All Roles',
                            style: TextStyle(color: Colors.white))),
                    DropdownMenuItem(
                        value: 'admin',
                        child: Text('Admin',
                            style: TextStyle(color: Colors.white))),
                    DropdownMenuItem(
                        value: 'manager',
                        child: Text('Manager',
                            style: TextStyle(color: Colors.white))),
                    DropdownMenuItem(
                        value: 'cashier',
                        child: Text('Cashier',
                            style: TextStyle(color: Colors.white))),
                  ],
                  onChanged: (val) => viewModel.updateRoleFilter(val ?? ''),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Table / List area
          Expanded(
            child: Card(
              child: viewModel.isBusy
                  ? const Center(child: CircularProgressIndicator())
                  : viewModel.users.isEmpty
                      ? const Center(child: Text('No users found'))
                      : isWide
                          ? _buildUsersTable(context, viewModel)
                          : _buildUsersList(context, viewModel),
            ),
          ),

          // Pagination
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Page ${viewModel.currentPage} of ${viewModel.totalPages}',
                style: const TextStyle(color: Colors.grey),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: viewModel.currentPage > 1
                        ? viewModel.previousPage
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    onPressed: viewModel.currentPage < viewModel.totalPages
                        ? viewModel.nextPage
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTable(
      BuildContext context, UserManagementViewModel viewModel) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: DataTable(
            horizontalMargin: 24,
            columnSpacing: 32,
            columns: const [
              DataColumn(
                  label: Text('NAME',
                      style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(
                  label: Text('EMAIL',
                      style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(
                  label: Text('ROLE',
                      style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(
                  label: Text('PERMISSIONS',
                      style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(
                  label: Text('ACTIONS',
                      style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: viewModel.users.map((user) {
              return DataRow(cells: [
                DataCell(Text(user.name)),
                DataCell(Text(user.email)),
                DataCell(
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: theme.primaryColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      user.role.toUpperCase(),
                      style: TextStyle(
                          fontSize: 11,
                          color: theme.primaryColor,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                DataCell(Text(user.permissions.join(', ').toUpperCase())),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined,
                            size: 20, color: Colors.blue),
                        onPressed: viewModel.isAdmin
                            ? () =>
                                _showEditUserDialog(context, viewModel, user)
                            : null,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 20, color: Colors.redAccent),
                        onPressed: viewModel.isAdmin
                            ? () => viewModel.deleteUser(user.id)
                            : null,
                      ),
                    ],
                  ),
                ),
              ]);
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildUsersList(
      BuildContext context, UserManagementViewModel viewModel) {
    final theme = Theme.of(context);
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: viewModel.users.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final user = viewModel.users[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF252830),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF2C2F36)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    user.name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit,
                            size: 18, color: Colors.blue),
                        onPressed: viewModel.isAdmin
                            ? () =>
                                _showEditUserDialog(context, viewModel, user)
                            : null,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete,
                            size: 18, color: Colors.redAccent),
                        onPressed: viewModel.isAdmin
                            ? () => viewModel.deleteUser(user.id)
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(user.email, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      user.role.toUpperCase(),
                      style: TextStyle(
                          fontSize: 10,
                          color: theme.primaryColor,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Perms: ${user.permissions.join(", ")}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddUserDialog(
      BuildContext context, UserManagementViewModel viewModel) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String role = 'cashier';
    List<String> permissions = ['sales'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add User Account'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailController,
                      decoration:
                          const InputDecoration(labelText: 'Email Address'),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passwordController,
                      decoration: const InputDecoration(labelText: 'Password'),
                      obscureText: true,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: role,
                      decoration: const InputDecoration(labelText: 'Role'),
                      items: const [
                        DropdownMenuItem(
                            value: 'admin',
                            child: Text('Admin',
                                style: TextStyle(color: Colors.white))),
                        DropdownMenuItem(
                            value: 'manager',
                            child: Text('Manager',
                                style: TextStyle(color: Colors.white))),
                        DropdownMenuItem(
                            value: 'cashier',
                            child: Text('Cashier',
                                style: TextStyle(color: Colors.white))),
                      ],
                      onChanged: (val) {
                        setState(() {
                          role = val ?? 'cashier';
                          if (role == 'admin') permissions = ['all'];
                          if (role == 'manager') {
                            permissions = ['inventory', 'sales'];
                          }
                          if (role == 'cashier') permissions = ['sales'];
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('CANCEL'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      await viewModel.createUser(
                        nameController.text,
                        emailController.text,
                        passwordController.text,
                        role,
                        permissions,
                      );
                      Navigator.pop(context);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString())),
                      );
                    }
                  },
                  child: const Text('ADD'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditUserDialog(BuildContext context,
      UserManagementViewModel viewModel, CompanyUser user) {
    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);
    String role = user.role;
    List<String> permissions = List<String>.from(user.permissions);
    String status = 'active'; // default

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Edit User Account'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailController,
                      decoration:
                          const InputDecoration(labelText: 'Email Address'),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: role,
                      decoration: const InputDecoration(labelText: 'Role'),
                      items: const [
                        DropdownMenuItem(
                            value: 'admin',
                            child: Text('Admin',
                                style: TextStyle(color: Colors.white))),
                        DropdownMenuItem(
                            value: 'manager',
                            child: Text('Manager',
                                style: TextStyle(color: Colors.white))),
                        DropdownMenuItem(
                            value: 'cashier',
                            child: Text('Cashier',
                                style: TextStyle(color: Colors.white))),
                      ],
                      onChanged: (val) {
                        setState(() {
                          role = val ?? 'cashier';
                          if (role == 'admin') permissions = ['all'];
                          if (role == 'manager') {
                            permissions = ['inventory', 'sales'];
                          }
                          if (role == 'cashier') permissions = ['sales'];
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('CANCEL'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      await viewModel.updateUser(
                        user.id,
                        nameController.text,
                        emailController.text,
                        role,
                        permissions,
                        status,
                      );
                      Navigator.pop(context);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString())),
                      );
                    }
                  },
                  child: const Text('SAVE'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  UserManagementViewModel viewModelBuilder(BuildContext context) =>
      UserManagementViewModel()..init();

  @override
  void onViewModelReady(UserManagementViewModel viewModel) {
    viewModel.init();
  }
}
