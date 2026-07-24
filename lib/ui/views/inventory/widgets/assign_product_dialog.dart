import 'package:flutter/material.dart';
import 'package:saas_user/repositories/inventory_repository.dart';

class AssignProductDialog extends StatefulWidget {
  final ProductModel product;
  final List<RackModel> racks;
  final Function(String productId, String? rackId) onAssign;

  const AssignProductDialog({
    Key? key,
    required this.product,
    required this.racks,
    required this.onAssign,
  }) : super(key: key);

  @override
  State<AssignProductDialog> createState() => _AssignProductDialogState();
}

class _AssignProductDialogState extends State<AssignProductDialog> {
  String? _selectedRackId;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _selectedRackId = widget.product.rackId;
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
    });

    try {
      await widget.onAssign(widget.product.id, _selectedRackId);
      Navigator.pop(context);
    } catch (_) {
      setState(() {
        _loading = false;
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
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Assign Product to Rack',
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
            Text(
              'Product: ${widget.product.name}',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              'SKU: ${widget.product.sku}',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              dropdownColor: const Color(0xFF1E2024),
              initialValue: _selectedRackId,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Select Target Storage Rack/Bin',
                labelStyle: TextStyle(color: Colors.grey),
              ),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('Unassigned / Clear Location',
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
                      : const Text('Assign Rack'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
