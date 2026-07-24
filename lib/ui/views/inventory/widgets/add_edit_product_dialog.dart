import 'dart:math';
import 'package:flutter/material.dart';
import 'package:saas_user/repositories/inventory_repository.dart';

class AddEditProductDialog extends StatefulWidget {
  final ProductModel? product;
  final List<CategoryModel> categories;
  final List<RackModel> racks;
  final Function({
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
  }) onSave;

  const AddEditProductDialog({
    Key? key,
    this.product,
    required this.categories,
    required this.racks,
    required this.onSave,
  }) : super(key: key);

  @override
  State<AddEditProductDialog> createState() => _AddEditProductDialogState();
}

class _AddEditProductDialogState extends State<AddEditProductDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _skuController;
  late TextEditingController _barcodeController;
  late TextEditingController _purchasePriceController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _wholesalePriceController;
  late TextEditingController _gstController;
  late TextEditingController _stockController;
  late TextEditingController _minStockController;
  late TextEditingController _maxStockController;
  late TextEditingController _imageController;

  String? _selectedCategoryId;
  String? _selectedRackId;
  String _unit = 'pcs';
  bool _loading = false;
  String? _errorMessage;

  final List<String> _units = ['pcs', 'box', 'kg', 'ltr', 'pack', 'g', 'ml'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _skuController = TextEditingController(text: widget.product?.sku ?? '');
    _barcodeController =
        TextEditingController(text: widget.product?.barcode ?? '');
    _purchasePriceController = TextEditingController(
        text: widget.product != null
            ? widget.product!.purchasePrice.toString()
            : '');
    _sellingPriceController = TextEditingController(
        text: widget.product != null
            ? widget.product!.sellingPrice.toString()
            : '');
    _wholesalePriceController = TextEditingController(
        text: widget.product != null
            ? widget.product!.wholesalePrice.toString()
            : '0');
    _gstController = TextEditingController(
        text: widget.product != null ? widget.product!.gst.toString() : '0');
    _stockController = TextEditingController(
        text: widget.product != null ? widget.product!.stock.toString() : '0');
    _minStockController = TextEditingController(
        text:
            widget.product != null ? widget.product!.minStock.toString() : '5');
    _maxStockController = TextEditingController(
        text: widget.product != null
            ? widget.product!.maxStock.toString()
            : '100');
    _imageController = TextEditingController(
        text: (widget.product?.images.isNotEmpty == true)
            ? widget.product!.images.first
            : '');

    _unit = widget.product?.unit ?? 'pcs';
    if (!_units.contains(_unit)) {
      _units.add(_unit);
    }

    if (widget.product != null) {
      _selectedCategoryId = widget.product!.categoryId;
      _selectedRackId = widget.product!.rackId;
    } else if (widget.categories.isNotEmpty) {
      _selectedCategoryId = widget.categories.first.id;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    _purchasePriceController.dispose();
    _sellingPriceController.dispose();
    _wholesalePriceController.dispose();
    _gstController.dispose();
    _stockController.dispose();
    _minStockController.dispose();
    _maxStockController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  void _generateSku() {
    final random = Random();
    final num = random.nextInt(900000) + 100000;
    _skuController.text = 'SKU-$num';
    setState(() {});
  }

  void _generateBarcode() {
    final random = Random();
    // Simulate standard EAN-13 code (using prefix 890 for India or similar just for demo)
    const prefix = '890';
    String numbers = '';
    for (int i = 0; i < 9; i++) {
      numbers += random.nextInt(10).toString();
    }
    // Calculate checksum digit
    final full12 = prefix + numbers;
    int sum = 0;
    for (int i = 0; i < 12; i++) {
      int factor = (i % 2 == 0) ? 1 : 3;
      sum += int.parse(full12[i]) * factor;
    }
    int checkDigit = (10 - (sum % 10)) % 10;
    _barcodeController.text = full12 + checkDigit.toString();
    setState(() {});
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      setState(() {
        _errorMessage = 'Please select a category';
      });
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final List<String> images = [];
      if (_imageController.text.trim().isNotEmpty) {
        images.add(_imageController.text.trim());
      }

      await widget.onSave(
        id: widget.product?.id,
        name: _nameController.text.trim(),
        sku: _skuController.text.trim(),
        barcode: _barcodeController.text.trim(),
        categoryId: _selectedCategoryId!,
        purchasePrice: double.tryParse(_purchasePriceController.text) ?? 0.0,
        sellingPrice: double.tryParse(_sellingPriceController.text) ?? 0.0,
        wholesalePrice: double.tryParse(_wholesalePriceController.text) ?? 0.0,
        gst: double.tryParse(_gstController.text) ?? 0.0,
        unit: _unit,
        rackId: _selectedRackId,
        stock: int.tryParse(_stockController.text) ?? 0,
        minStock: int.tryParse(_minStockController.text) ?? 0,
        maxStock: int.tryParse(_maxStockController.text) ?? 0,
        images: images,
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
    return Dialog(
      backgroundColor: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Container(
        width: 600,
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
                      widget.product != null ? 'Edit Product' : 'Add Product',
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

                // General details row
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _nameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Product Name',
                          labelStyle: TextStyle(color: Colors.grey),
                          hintText: 'e.g. Wireless Mouse',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Product name is required'
                                : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        dropdownColor: const Color(0xFF1E2024),
                        initialValue: _selectedCategoryId,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                        items: widget.categories.map((c) {
                          return DropdownMenuItem<String>(
                            value: c.id,
                            child: Text(c.name),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedCategoryId = val;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Barcode and SKU Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _skuController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'SKU (Stock Keeping Unit)',
                          labelStyle: const TextStyle(color: Colors.grey),
                          suffixIcon: TextButton(
                            onPressed: _generateSku,
                            child: const Text('Generate',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'SKU is required'
                                : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _barcodeController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Barcode (UPC/EAN) (Optional)',
                          labelStyle: const TextStyle(color: Colors.grey),
                          suffixIcon: TextButton(
                            onPressed: _generateBarcode,
                            child: const Text('Generate',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Pricing Row
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _purchasePriceController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Purchase Price (\$)',
                          labelStyle: TextStyle(color: Colors.grey),
                          hintText: '0.00',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Required';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Must be a number';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _sellingPriceController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Selling Price (\$)',
                          labelStyle: TextStyle(color: Colors.grey),
                          hintText: '0.00',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Required';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Must be a number';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _wholesalePriceController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Wholesale Price (\$)',
                          labelStyle: TextStyle(color: Colors.grey),
                          hintText: '0.00',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _gstController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'GST (%)',
                          labelStyle: TextStyle(color: Colors.grey),
                          hintText: '0',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Stock details Row
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Initial/Current Stock',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Required';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Must be integer';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _minStockController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Min Alert Stock',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _maxStockController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Max Threshold Stock',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Layout details Row
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        dropdownColor: const Color(0xFF1E2024),
                        initialValue: _unit,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Unit of Measure',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                        items: _units.map((u) {
                          return DropdownMenuItem<String>(
                            value: u,
                            child: Text(u),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _unit = val;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        dropdownColor: const Color(0xFF1E2024),
                        initialValue: _selectedRackId,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Storage Bin / Rack Location',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('Unassigned / Default',
                                style: TextStyle(color: Colors.grey)),
                          ),
                          ...widget.racks.map((r) {
                            return DropdownMenuItem<String>(
                              value: r.id,
                              child: Text(r.displayName),
                            );
                          }).toList(),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedRackId = val;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Image URL
                TextFormField(
                  controller: _imageController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Product Image URL (Optional)',
                    labelStyle: TextStyle(color: Colors.grey),
                    hintText: 'https://...',
                  ),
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
                          : const Text('Save Product'),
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
