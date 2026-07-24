import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'register_company_viewmodel.dart';

class RegisterCompanyView extends StackedView<RegisterCompanyViewModel> {
  const RegisterCompanyView({Key? key}) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    RegisterCompanyViewModel viewModel,
    Widget? child,
  ) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 750;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Your Company'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: viewModel.navigateToLogin,
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              constraints: BoxConstraints(maxWidth: isWide ? 900 : 480),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Create Company Account',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Set up your organizational profile and default owner details',
                        style: TextStyle(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                                child:
                                    _buildCompanySection(context, viewModel)),
                            const SizedBox(width: 32),
                            Expanded(
                                child: _buildAdminSection(context, viewModel)),
                          ],
                        )
                      else ...[
                        _buildCompanySection(context, viewModel),
                        const SizedBox(height: 32),
                        const Divider(),
                        const SizedBox(height: 16),
                        _buildAdminSection(context, viewModel),
                      ],
                      const SizedBox(height: 32),
                      if (viewModel.errorMessage != null) ...[
                        Text(
                          viewModel.errorMessage!,
                          style: const TextStyle(color: Colors.redAccent),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                      ],
                      ElevatedButton(
                        onPressed: viewModel.isBusy ? null : viewModel.register,
                        child: viewModel.isBusy
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('REGISTER & GET STARTED'),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: viewModel.navigateToLogin,
                        child: Text(
                          'Already have an account? Log in',
                          style: TextStyle(color: theme.primaryColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompanySection(
      BuildContext context, RegisterCompanyViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '1. Company Information',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Company Name *',
            prefixIcon: Icon(Icons.business),
          ),
          onChanged: (val) => viewModel.updateField('companyName', val),
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Unique Code (e.g. APEX) *',
            prefixIcon: Icon(Icons.code),
          ),
          onChanged: (val) => viewModel.updateField('companyCode', val),
        ),
        const SizedBox(height: 16),
        TextField(
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Company Email *',
            prefixIcon: Icon(Icons.email),
          ),
          onChanged: (val) => viewModel.updateField('companyEmail', val),
        ),
        const SizedBox(height: 16),
        TextField(
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Company Phone',
            prefixIcon: Icon(Icons.phone),
          ),
          onChanged: (val) => viewModel.updateField('companyPhone', val),
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Physical Address',
            prefixIcon: Icon(Icons.location_on),
          ),
          onChanged: (val) => viewModel.updateField('companyAddress', val),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  labelText: 'GST Number',
                  prefixIcon: Icon(Icons.receipt),
                ),
                onChanged: (val) => viewModel.updateField('gst', val),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: viewModel.currency,
                decoration: const InputDecoration(
                  labelText: 'Currency',
                  prefixIcon: Icon(Icons.monetization_on),
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'USD',
                      child: Text('USD (\$)',
                          style: TextStyle(color: Colors.white))),
                  DropdownMenuItem(
                      value: 'INR',
                      child: Text('INR (₹)',
                          style: TextStyle(color: Colors.white))),
                  DropdownMenuItem(
                      value: 'EUR',
                      child: Text('EUR (€)',
                          style: TextStyle(color: Colors.white))),
                  DropdownMenuItem(
                      value: 'GBP',
                      child: Text('GBP (£)',
                          style: TextStyle(color: Colors.white))),
                ],
                onChanged: (val) =>
                    viewModel.updateField('currency', val ?? 'USD'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Brand Logo URL',
            prefixIcon: Icon(Icons.image),
          ),
          onChanged: (val) => viewModel.updateField('logo', val),
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Theme Color (Hex, e.g. #0052cc)',
            prefixIcon: Icon(Icons.color_lens),
          ),
          onChanged: (val) => viewModel.updateField('themeColor', val),
        ),
      ],
    );
  }

  Widget _buildAdminSection(
      BuildContext context, RegisterCompanyViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '2. Administrator Account',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Full Name *',
            prefixIcon: Icon(Icons.person),
          ),
          onChanged: (val) => viewModel.updateField('adminName', val),
        ),
        const SizedBox(height: 16),
        TextField(
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Admin Email Address *',
            prefixIcon: Icon(Icons.alternate_email),
          ),
          onChanged: (val) => viewModel.updateField('adminEmail', val),
        ),
        const SizedBox(height: 16),
        TextField(
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Create Password *',
            prefixIcon: Icon(Icons.vpn_key),
          ),
          onChanged: (val) => viewModel.updateField('adminPassword', val),
        ),
      ],
    );
  }

  @override
  RegisterCompanyViewModel viewModelBuilder(BuildContext context) =>
      RegisterCompanyViewModel();
}
