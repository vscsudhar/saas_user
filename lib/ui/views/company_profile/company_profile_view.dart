import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'company_profile_viewmodel.dart';

class CompanyProfileView extends StackedView<CompanyProfileViewModel> {
  const CompanyProfileView({Key? key}) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    CompanyProfileViewModel viewModel,
    Widget? child,
  ) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 800;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Company Profile',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Manage your organizational settings and custom theme colors',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: viewModel.isSaving ? null : viewModel.save,
                icon: viewModel.isSaving
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save),
                label: const Text('Save Changes'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (viewModel.errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.redAccent),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.redAccent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      viewModel.errorMessage!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          Expanded(
            child: Card(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                              child: _buildDetailsFields(context, viewModel)),
                          const SizedBox(width: 32),
                          Expanded(
                              child: _buildBrandingFields(context, viewModel)),
                        ],
                      )
                    : Column(
                        children: [
                          _buildBrandingFields(context, viewModel),
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 24),
                          _buildDetailsFields(context, viewModel),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandingFields(
      BuildContext context, CompanyProfileViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Branding & Style Settings',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        // Logo preview
        if (viewModel.logo.isNotEmpty)
          Center(
            child: Container(
              height: 120,
              width: 120,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF2C2F36)),
                image: DecorationImage(
                  image: NetworkImage(viewModel.logo),
                  fit: BoxFit.cover,
                  onError: (_, __) {},
                ),
              ),
              child: viewModel.logo.startsWith('http')
                  ? null
                  : const Center(
                      child: Icon(Icons.broken_image, color: Colors.grey)),
            ),
          ),
        TextField(
          controller: TextEditingController(text: viewModel.logo)
            ..selection = TextSelection.fromPosition(
                TextPosition(offset: viewModel.logo.length)),
          decoration: const InputDecoration(
            labelText: 'Brand Logo URL',
            prefixIcon: Icon(Icons.link),
          ),
          onChanged: (val) => viewModel.updateField('logo', val),
        ),
        const SizedBox(height: 16),
        TextField(
          readOnly: true,
          controller: TextEditingController(text: viewModel.themeColor),
          decoration: const InputDecoration(
            labelText: 'Theme Color (Hex, e.g. #0052cc)',
            prefixIcon: Icon(Icons.palette),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Select Theme Color',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            '#9600FF', // Purple (Default)
            '#0052CC', // Blue
            '#00A86B', // Green
            '#E53935', // Red
            '#FB8C00', // Orange
            '#00ACC1', // Teal
            '#E91E63', // Pink
          ].map((colorHex) {
            final cleanHex = colorHex.replaceAll('#', '');
            final colorVal = int.parse('FF$cleanHex', radix: 16);
            final color = Color(colorVal);
            final isSelected =
                viewModel.themeColor.toLowerCase() == colorHex.toLowerCase();

            return GestureDetector(
              onTap: () => viewModel.updateField('themeColor', colorHex),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.transparent,
                    width: 2.5,
                  ),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 18,
                      )
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDetailsFields(
      BuildContext context, CompanyProfileViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact & Tax Details',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: TextEditingController(text: viewModel.name)
            ..selection = TextSelection.fromPosition(
                TextPosition(offset: viewModel.name.length)),
          decoration: const InputDecoration(
            labelText: 'Company Name',
            prefixIcon: Icon(Icons.business),
          ),
          onChanged: (val) => viewModel.updateField('name', val),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: TextEditingController(text: viewModel.email)
            ..selection = TextSelection.fromPosition(
                TextPosition(offset: viewModel.email.length)),
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Company Email',
            prefixIcon: Icon(Icons.email),
          ),
          onChanged: (val) => viewModel.updateField('email', val),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: TextEditingController(text: viewModel.phone)
            ..selection = TextSelection.fromPosition(
                TextPosition(offset: viewModel.phone.length)),
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Company Phone',
            prefixIcon: Icon(Icons.phone),
          ),
          onChanged: (val) => viewModel.updateField('phone', val),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: TextEditingController(text: viewModel.address)
            ..selection = TextSelection.fromPosition(
                TextPosition(offset: viewModel.address.length)),
          decoration: const InputDecoration(
            labelText: 'Physical Address',
            prefixIcon: Icon(Icons.location_on),
          ),
          onChanged: (val) => viewModel.updateField('address', val),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: TextEditingController(text: viewModel.gst)
                  ..selection = TextSelection.fromPosition(
                      TextPosition(offset: viewModel.gst.length)),
                decoration: const InputDecoration(
                  labelText: 'GST Number',
                  prefixIcon: Icon(Icons.description),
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
      ],
    );
  }

  @override
  CompanyProfileViewModel viewModelBuilder(BuildContext context) =>
      CompanyProfileViewModel()..init();

  @override
  void onViewModelReady(CompanyProfileViewModel viewModel) {
    viewModel.init();
  }
}
