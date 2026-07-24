import 'package:flutter/material.dart';
import 'package:saas_user/repositories/inventory_repository.dart';
import 'package:saas_user/ui/views/inventory/widgets/barcode_widget.dart';

class BarcodeScannerDialog extends StatefulWidget {
  final List<ProductModel> products; // Optional, to help select demo barcodes
  final Function(ProductModel) onProductFound;

  const BarcodeScannerDialog({
    Key? key,
    required this.products,
    required this.onProductFound,
  }) : super(key: key);

  @override
  State<BarcodeScannerDialog> createState() => _BarcodeScannerDialogState();
}

class _BarcodeScannerDialogState extends State<BarcodeScannerDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _searching = false;
  String? _error;
  ProductModel? _matchedProduct;

  void _scanBarcode(String code) {
    if (code.isEmpty) return;
    setState(() {
      _searching = true;
      _error = null;
      _matchedProduct = null;
    });

    // Match code from passed products or seek from list
    final cleanCode = code.trim();
    ProductModel? match;
    try {
      match = widget.products.firstWhere(
        (p) => p.barcode == cleanCode || p.sku == cleanCode,
      );
    } catch (_) {
      // not found in memory
    }

    if (match != null) {
      setState(() {
        _matchedProduct = match;
        _searching = false;
      });
    } else {
      setState(() {
        _searching = false;
        _error = 'No product matching Barcode/SKU found in local inventory.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final demoBarcodes = widget.products
        .where((p) => p.barcode.isNotEmpty)
        .map((p) => p.barcode)
        .take(5)
        .toList();

    return Dialog(
      backgroundColor: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Container(
        width: 420,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.qr_code_scanner, color: Colors.white, size: 24),
                    SizedBox(width: 12),
                    Text(
                      'Barcode Scanner',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
            const Divider(color: Color(0xFF2C2F36), height: 24),
            const Text(
              'Simulate physical hardware scan by typing a Barcode or SKU, or click a demo code below.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Scan / Type Barcode or SKU',
                labelStyle: const TextStyle(color: Colors.grey),
                hintText: 'e.g. 8901030752541',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search, color: Colors.white),
                  onPressed: () => _scanBarcode(_controller.text),
                ),
              ),
              onSubmitted: _scanBarcode,
            ),
            const SizedBox(height: 16),
            if (demoBarcodes.isNotEmpty) ...[
              const Text(
                'Available Barcodes in System:',
                style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: demoBarcodes.map((code) {
                  return ActionChip(
                    backgroundColor: const Color(0xFF2C2F36),
                    labelStyle:
                        const TextStyle(color: Colors.white, fontSize: 12),
                    label: Text(code),
                    onPressed: () {
                      _controller.text = code;
                      _scanBarcode(code);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
            if (_searching)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: CircularProgressIndicator(),
                ),
              ),
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.redAccent, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(
                            color: Colors.redAccent, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (_matchedProduct != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: theme.primaryColor.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.inventory,
                            color: theme.primaryColor, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Product Matched!',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _matchedProduct!.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'SKU: ${_matchedProduct!.sku}  |  Unit: ${_matchedProduct!.unit}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Price: \$${_matchedProduct!.sellingPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13),
                        ),
                        Text(
                          'Stock: ${_matchedProduct!.stock}',
                          style: TextStyle(
                            color: _matchedProduct!.stock <=
                                    _matchedProduct!.minStock
                                ? Colors.redAccent
                                : Colors.greenAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    BarcodeWidget(
                      barcode: _matchedProduct!.barcode,
                      height: 50,
                      width: 160,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  widget.onProductFound(_matchedProduct!);
                  Navigator.pop(context);
                },
                child: const Text('Confirm Selection'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
