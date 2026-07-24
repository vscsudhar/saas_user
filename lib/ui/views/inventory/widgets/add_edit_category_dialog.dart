import 'package:flutter/material.dart';
import 'package:saas_user/repositories/inventory_repository.dart';

class AddEditCategoryDialog extends StatefulWidget {
  final CategoryModel? category;
  final List<CategoryModel> allCategories;
  final Function({
    String? id,
    required String name,
    String? parentCategoryId,
    required String image,
    required String status,
  }) onSave;

  const AddEditCategoryDialog({
    Key? key,
    this.category,
    required this.allCategories,
    required this.onSave,
  }) : super(key: key);

  @override
  State<AddEditCategoryDialog> createState() => _AddEditCategoryDialogState();
}

class _AddEditCategoryDialogState extends State<AddEditCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _imageController;

  String? _selectedParentId;
  String _status = 'active';
  bool _loading = false;
  String? _errorMessage;

  // Preset beautiful sample category image URLs to save manual typing
  final List<Map<String, String>> _presets = [
    {
      'name': 'Electronics',
      'url':
          'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=150&auto=format&fit=crop&q=60'
    },
    {
      'name': 'Clothing',
      'url':
          'https://images.unsplash.com/photo-1489987707025-afc232f7ea0f?w=150&auto=format&fit=crop&q=60'
    },
    {
      'name': 'Groceries',
      'url':
          'https://images.unsplash.com/photo-1542838132-92c53300491e?w=150&auto=format&fit=crop&q=60'
    },
    {
      'name': 'Furniture',
      'url':
          'https://images.unsplash.com/photo-1524758631624-e2822e304c36?w=150&auto=format&fit=crop&q=60'
    },
    {
      'name': 'Automotive',
      'url':
          'https://images.unsplash.com/photo-1486006920555-c77dce18193b?w=150&auto=format&fit=crop&q=60'
    },
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _imageController =
        TextEditingController(text: widget.category?.image ?? '');
    _status = widget.category?.status ?? 'active';

    // Ensure we filter out the category itself to prevent parenting cycles in dropdown
    final candidateParentId = widget.category?.parentCategoryId;
    if (candidateParentId != null && candidateParentId.isNotEmpty) {
      _selectedParentId = candidateParentId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      await widget.onSave(
        id: widget.category?.id,
        name: _nameController.text.trim(),
        parentCategoryId: _selectedParentId,
        image: _imageController.text.trim(),
        status: _status,
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Exclude the current category (and its descendants, ideally, but excluding itself is the primary check)
    final dropdownCategories = widget.allCategories
        .where((c) => widget.category == null || c.id != widget.category!.id)
        .toList();

    return Dialog(
      backgroundColor: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Container(
        width: 480,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.category != null
                          ? 'Edit Category'
                          : 'Add Category',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () => Navigator.pop(context),
                    )
                  ],
                ),
                const Divider(color: Color(0xFF2C2F36), height: 24),

                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.withOpacity(0.3)),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                          color: Colors.redAccent, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Name
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Category Name',
                    labelStyle: TextStyle(color: Colors.grey),
                    hintText: 'e.g. Home Appliances',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Category name is required'
                      : null,
                ),
                const SizedBox(height: 20),

                // Parent Category
                DropdownButtonFormField<String>(
                  dropdownColor: const Color(0xFF1E2024),
                  initialValue: _selectedParentId,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Parent Category (Optional)',
                    labelStyle: TextStyle(color: Colors.grey),
                  ),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('None (Top Level Category)',
                          style: TextStyle(color: Colors.grey)),
                    ),
                    ...dropdownCategories.map((c) {
                      return DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(c.name),
                      );
                    }).toList(),
                  ],
                  onChanged: (val) {
                    setState(() {
                      _selectedParentId = val;
                    });
                  },
                ),
                const SizedBox(height: 20),

                // Image URL
                TextFormField(
                  controller: _imageController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Image URL (Optional)',
                    labelStyle: TextStyle(color: Colors.grey),
                    hintText: 'https://...',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),

                // Presets
                const Text(
                  'Quick Preset Images:',
                  style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _presets.map((preset) {
                    return ActionChip(
                      backgroundColor: const Color(0xFF2C2F36),
                      labelStyle:
                          const TextStyle(color: Colors.white, fontSize: 11),
                      label: Text(preset['name']!),
                      onPressed: () {
                        _imageController.text = preset['url']!;
                        setState(() {});
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Status
                DropdownButtonFormField<String>(
                  dropdownColor: const Color(0xFF1E2024),
                  initialValue: _status,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    labelStyle: TextStyle(color: Colors.grey),
                  ),
                  items: const [
                    DropdownMenuItem<String>(
                        value: 'active', child: Text('Active')),
                    DropdownMenuItem<String>(
                        value: 'inactive', child: Text('Inactive')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _status = val;
                      });
                    }
                  },
                ),
                const SizedBox(height: 32),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _loading ? null : () => Navigator.pop(context),
                      child: const Text('Cancel',
                          style: TextStyle(color: Colors.grey)),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Save Category'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
