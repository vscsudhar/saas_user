import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'settings_viewmodel.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({Key? key}) : super(key: key);

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _gstController;
  late TextEditingController _currencyController;
  final TextEditingController _restoreJsonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();
    _gstController = TextEditingController();
    _currencyController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _gstController.dispose();
    _currencyController.dispose();
    _restoreJsonController.dispose();
    super.dispose();
  }

  void _syncProfileControllers(SettingsViewModel viewModel) {
    if (viewModel.settings != null) {
      _nameController.text = viewModel.settings!.name;
      _emailController.text = viewModel.settings!.email;
      _phoneController.text = viewModel.settings!.phone;
      _addressController.text = viewModel.settings!.address;
      _gstController.text = viewModel.settings!.gst;
      _currencyController.text = viewModel.settings!.currency;
    }
  }

  void _showRestoreDialog(BuildContext context, SettingsViewModel viewModel) {
    _restoreJsonController.clear();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E2024),
          title: const Text('Restore Database Backup',
              style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Paste the JSON backup payload text below to restore products, categories, racks, and customer data.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _restoreJsonController,
                maxLines: 6,
                style: const TextStyle(color: Colors.white, fontSize: 11),
                decoration: const InputDecoration(
                  hintText: '{"exportedAt":"...", "products":[...]}',
                  hintStyle: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                if (_restoreJsonController.text.trim().isNotEmpty) {
                  viewModel.triggerBackupRestore(_restoreJsonController.text);
                  Navigator.pop(context);
                }
              },
              child: const Text('Restore Backup'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width > 900;

    return ViewModelBuilder<SettingsViewModel>.reactive(
      viewModelBuilder: () => SettingsViewModel(),
      onViewModelReady: (viewModel) async {
        await viewModel.init();
        _syncProfileControllers(viewModel);
      },
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF131416),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Store Configurations & Settings',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Customize company billing properties, GST templates, thermal print hardware settings, and backup data tables.',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Form column left
                      Expanded(
                        flex: isWide ? 6 : 1,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildCardSection(
                                title: 'Company & Tax Configurations',
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: _nameController,
                                          style: const TextStyle(
                                              color: Colors.white),
                                          decoration: const InputDecoration(
                                              labelText: 'Company Name',
                                              labelStyle: TextStyle(
                                                  color: Colors.grey)),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _gstController,
                                          style: const TextStyle(
                                              color: Colors.white),
                                          decoration: const InputDecoration(
                                              labelText:
                                                  'GST / Tax Registration ID',
                                              labelStyle: TextStyle(
                                                  color: Colors.grey)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: _emailController,
                                          style: const TextStyle(
                                              color: Colors.white),
                                          decoration: const InputDecoration(
                                              labelText: 'Contact Email',
                                              labelStyle: TextStyle(
                                                  color: Colors.grey)),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _phoneController,
                                          style: const TextStyle(
                                              color: Colors.white),
                                          decoration: const InputDecoration(
                                              labelText: 'Store Phone',
                                              labelStyle: TextStyle(
                                                  color: Colors.grey)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: _addressController,
                                          style: const TextStyle(
                                              color: Colors.white),
                                          decoration: const InputDecoration(
                                              labelText: 'Address Details',
                                              labelStyle: TextStyle(
                                                  color: Colors.grey)),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _currencyController,
                                          style: const TextStyle(
                                              color: Colors.white),
                                          decoration: const InputDecoration(
                                              labelText: 'POS Currency Code',
                                              labelStyle: TextStyle(
                                                  color: Colors.grey)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 24, vertical: 12),
                                      ),
                                      onPressed: () {
                                        viewModel.updateCompanyProfile(
                                          name: _nameController.text.trim(),
                                          email: _emailController.text.trim(),
                                          phone: _phoneController.text.trim(),
                                          address:
                                              _addressController.text.trim(),
                                          gst: _gstController.text.trim(),
                                          currency:
                                              _currencyController.text.trim(),
                                        );
                                      },
                                      child: const Text('Save Profile Config'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _buildCardSection(
                                title:
                                    'POS Print Template & Hardware Configuration',
                                children: [
                                  DropdownButtonFormField<String>(
                                    dropdownColor: const Color(0xFF1E2024),
                                    initialValue: viewModel.printerPort,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                        labelText: 'Receipt Printer Connection',
                                        labelStyle:
                                            TextStyle(color: Colors.grey)),
                                    items: const [
                                      DropdownMenuItem(
                                          value: 'USB Port (Auto-detect)',
                                          child: Text(
                                              'USB Local Thermal Printer')),
                                      DropdownMenuItem(
                                          value: 'Bluetooth Port (POS-80)',
                                          child: Text(
                                              'Bluetooth Thermal Printer')),
                                      DropdownMenuItem(
                                          value: 'Network Port (TCP 9100)',
                                          child: Text(
                                              'Ethernet Network Printer (TCP/IP)')),
                                    ],
                                    onChanged: (val) => viewModel
                                        .updateDeviceSettings(printer: val),
                                  ),
                                  const SizedBox(height: 16),
                                  DropdownButtonFormField<String>(
                                    dropdownColor: const Color(0xFF1E2024),
                                    initialValue: viewModel.invoiceTemplate,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                        labelText:
                                            'Default Receipt Template format',
                                        labelStyle:
                                            TextStyle(color: Colors.grey)),
                                    items: const [
                                      DropdownMenuItem(
                                          value: 'thermal',
                                          child: Text(
                                              'Standard 80mm Roll Ticket (Thermal)')),
                                      DropdownMenuItem(
                                          value: 'a4',
                                          child: Text(
                                              'Standard A4 Portrait invoice layout')),
                                    ],
                                    onChanged: (val) => viewModel
                                        .updateDeviceSettings(template: val),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isWide) const SizedBox(width: 16),

                      // Sidebar configurations right
                      Expanded(
                        flex: isWide ? 4 : 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildCardSection(
                              title: 'Local Preferences',
                              children: [
                                DropdownButtonFormField<String>(
                                  dropdownColor: const Color(0xFF1E2024),
                                  initialValue: viewModel.activeLanguage,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: const InputDecoration(
                                      labelText: 'System Language',
                                      labelStyle:
                                          TextStyle(color: Colors.grey)),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'en',
                                        child: Text('English (US)')),
                                    DropdownMenuItem(
                                        value: 'es',
                                        child: Text('Spanish (ES)')),
                                    DropdownMenuItem(
                                        value: 'hi', child: Text('Hindi (HI)')),
                                  ],
                                  onChanged: (val) => viewModel
                                      .updateDeviceSettings(language: val),
                                ),
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  dropdownColor: const Color(0xFF1E2024),
                                  initialValue: viewModel.activeTheme,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: const InputDecoration(
                                      labelText: 'Application Theme',
                                      labelStyle:
                                          TextStyle(color: Colors.grey)),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'dark',
                                        child:
                                            Text('Premium Dark Glassmorphic')),
                                    DropdownMenuItem(
                                        value: 'light',
                                        child: Text('Standard Light Mode')),
                                  ],
                                  onChanged: (val) => viewModel
                                      .updateDeviceSettings(theme: val),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildCardSection(
                              title: 'Backup & Restore Data',
                              children: [
                                const Text(
                                  'Safeguard your warehouse directories and invoices. Backups export a single portable config file.',
                                  style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                      height: 1.4),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Colors.white.withOpacity(0.02),
                                    side: const BorderSide(
                                        color: Color(0xFF2C2F36)),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                  ),
                                  onPressed: viewModel.triggerBackupExport,
                                  icon: const Icon(Icons.download,
                                      color: Colors.blueAccent),
                                  label: const Text(
                                      'Export JSON Database Backup',
                                      style: TextStyle(color: Colors.white)),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Colors.red.withOpacity(0.1),
                                    side: const BorderSide(
                                        color: Colors.redAccent),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                  ),
                                  onPressed: () =>
                                      _showRestoreDialog(context, viewModel),
                                  icon: const Icon(Icons.upload,
                                      color: Colors.redAccent),
                                  label: const Text('Restore Database Backup',
                                      style:
                                          TextStyle(color: Colors.redAccent)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCardSection({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      color: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.white),
            ),
            const Divider(color: Color(0xFF2C2F36), height: 24),
            ...children,
          ],
        ),
      ),
    );
  }
}
