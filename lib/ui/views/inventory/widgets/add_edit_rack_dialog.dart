import 'package:flutter/material.dart';
import 'package:saas_user/repositories/inventory_repository.dart';

class AddEditRackDialog extends StatefulWidget {
  final RackModel? rack;
  final Function({
    String? id,
    required String zone,
    required String shelf,
    required String bin,
  }) onSave;

  const AddEditRackDialog({
    Key? key,
    this.rack,
    required this.onSave,
  }) : super(key: key);

  @override
  State<AddEditRackDialog> createState() => _AddEditRackDialogState();
}

class _AddEditRackDialogState extends State<AddEditRackDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _zoneController;
  late TextEditingController _shelfController;
  late TextEditingController _binController;

  bool _loading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _zoneController = TextEditingController(text: widget.rack?.zone ?? '');
    _shelfController = TextEditingController(text: widget.rack?.shelf ?? '');
    _binController = TextEditingController(text: widget.rack?.bin ?? '');
  }

  @override
  void dispose() {
    _zoneController.dispose();
    _shelfController.dispose();
    _binController.dispose();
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
        id: widget.rack?.id,
        zone: _zoneController.text.trim(),
        shelf: _shelfController.text.trim(),
        bin: _binController.text.trim(),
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
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.rack != null
                        ? 'Edit Rack Storage'
                        : 'Add Rack Storage',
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
                    style:
                        const TextStyle(color: Colors.redAccent, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Zone
              TextFormField(
                controller: _zoneController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Zone (e.g. Zone A)',
                  labelStyle: TextStyle(color: Colors.grey),
                  hintText: 'A',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Zone is required'
                    : null,
              ),
              const SizedBox(height: 20),

              // Shelf
              TextFormField(
                controller: _shelfController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Shelf (e.g. Shelf 1)',
                  labelStyle: TextStyle(color: Colors.grey),
                  hintText: '1',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Shelf is required'
                    : null,
              ),
              const SizedBox(height: 20),

              // Bin
              TextFormField(
                controller: _binController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Bin / Position (e.g. Bin B10)',
                  labelStyle: TextStyle(color: Colors.grey),
                  hintText: 'B10',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Bin position is required'
                    : null,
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
                        : const Text('Save Rack'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
