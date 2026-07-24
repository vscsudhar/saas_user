import 'package:flutter/material.dart';
import 'package:saas_user/repositories/inventory_repository.dart';

class StockActionDialog extends StatefulWidget {
  final ProductModel product;
  final List<RackModel> racks;
  final Function(Map<String, dynamic> txData) onProcess;

  const StockActionDialog({
    Key? key,
    required this.product,
    required this.racks,
    required this.onProcess,
  }) : super(key: key);

  @override
  State<StockActionDialog> createState() => _StockActionDialogState();
}

class _StockActionDialogState extends State<StockActionDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _quantityController;
  late TextEditingController _reasonController;
  late TextEditingController _notesController;

  String _txType = 'stock_in';
  String? _selectedFromRackId;
  String? _selectedToRackId;
  bool _loading = false;
  String? _errorMessage;

  final Map<String, String> _typeLabels = {
    'stock_in': 'Stock In (Purchase/Replenish)',
    'stock_out': 'Stock Out (Sale/Decrease)',
    'opening_stock': 'Set Opening Stock (Direct Count)',
    'stock_adjustment': 'Stock Adjustment (Correction)',
    'damage_stock': 'Record Damaged Stock (Loss)',
    'transfer_stock': 'Transfer Stock (Move Location)',
  };

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(text: '');
    _reasonController = TextEditingController(text: '');
    _notesController = TextEditingController(text: '');

    _selectedFromRackId = widget.product.rackId;
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_txType == 'transfer_stock' && _selectedToRackId == null) {
      setState(() {
        _errorMessage = 'Please select a destination rack for transfer.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final double qty = double.tryParse(_quantityController.text) ?? 0.0;
      final txData = {
        'productId': widget.product.id,
        'type': _txType,
        'quantity': qty,
        'fromRack': _txType == 'transfer_stock' ? _selectedFromRackId : null,
        'toRack': _txType == 'transfer_stock' ? _selectedToRackId : null,
        'reason': _reasonController.text.trim(),
        'notes': _notesController.text.trim(),
      };

      await widget.onProcess(txData);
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
    final showRacks = _txType == 'transfer_stock';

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
                    const Text(
                      'Process Stock Transaction',
                      style: TextStyle(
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

                // Product details card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.02),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF2C2F36)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.inventory, color: Colors.grey, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.product.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'SKU: ${widget.product.sku} | Current Stock: ${widget.product.stock} ${widget.product.unit}',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Transaction type selection
                DropdownButtonFormField<String>(
                  dropdownColor: const Color(0xFF1E2024),
                  initialValue: _txType,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Transaction Action Type',
                    labelStyle: TextStyle(color: Colors.grey),
                  ),
                  items: _typeLabels.entries.map((e) {
                    return DropdownMenuItem<String>(
                      value: e.key,
                      child: Text(e.value),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _txType = val;
                      });
                    }
                  },
                ),
                const SizedBox(height: 20),

                // Quantity (disabled if just transferring rack layout without stock volume changes)
                TextFormField(
                  controller: _quantityController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: _txType == 'opening_stock'
                        ? 'New Stock Volume'
                        : 'Quantity (${widget.product.unit})',
                    labelStyle: const TextStyle(color: Colors.grey),
                    hintText: '0.00',
                  ),
                  validator: (value) {
                    if (_txType == 'transfer_stock') {
                      return null; // Qty ignored for layout moves
                    }
                    if (value == null || value.trim().isEmpty) {
                      return 'Required';
                    }
                    final num = double.tryParse(value);
                    if (num == null) return 'Must be numeric';
                    if (num <= 0) return 'Must be greater than 0';
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Rack Transfer selections
                if (showRacks) ...[
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          dropdownColor: const Color(0xFF1E2024),
                          initialValue: _selectedFromRackId,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'From Location',
                            labelStyle: TextStyle(color: Colors.grey),
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('Unassigned',
                                  style: TextStyle(color: Colors.grey)),
                            ),
                            ...widget.racks.map((r) {
                              return DropdownMenuItem<String>(
                                value: r.id,
                                child: Text(r.shortName),
                              );
                            }).toList(),
                          ],
                          onChanged: null, // Read-only current rack location
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          dropdownColor: const Color(0xFF1E2024),
                          initialValue: _selectedToRackId,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'To Location',
                            labelStyle: TextStyle(color: Colors.grey),
                          ),
                          items: widget.racks.map((r) {
                            return DropdownMenuItem<String>(
                              value: r.id,
                              child: Text(r.shortName),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedToRackId = val;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],

                // Reason for Audit
                TextFormField(
                  controller: _reasonController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Audit Reason (Required)',
                    labelStyle: TextStyle(color: Colors.grey),
                    hintText: 'e.g. Purchase order #8843, damaged on receive',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Audit reason is required'
                      : null,
                ),
                const SizedBox(height: 20),

                // Notes
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Additional Memo Notes (Optional)',
                    labelStyle: TextStyle(color: Colors.grey),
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
                          : const Text('Confirm Action'),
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
