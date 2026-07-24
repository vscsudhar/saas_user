import 'package:flutter/material.dart';
import 'package:saas_user/repositories/sale_repository.dart';
import 'package:saas_user/app/app.locator.dart';

class HeldBillsListDialog extends StatefulWidget {
  final Function(HoldBillModel bill) onResume;

  const HeldBillsListDialog({
    Key? key,
    required this.onResume,
  }) : super(key: key);

  @override
  State<HeldBillsListDialog> createState() => _HeldBillsListDialogState();
}

class _HeldBillsListDialogState extends State<HeldBillsListDialog> {
  final _saleRepo = locator<SaleRepository>();
  List<HoldBillModel> _bills = [];
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchHeldBills();
  }

  Future<void> _fetchHeldBills() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final list = await _saleRepo.getHeldBills();
      setState(() {
        _bills = list;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      });
    }
  }

  Future<void> _deleteBill(String id) async {
    try {
      await _saleRepo.deleteHeldBill(id);
      _fetchHeldBills();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Failed to delete draft: $e'),
            backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Container(
        width: 500,
        height: 480,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Held Bill Drafts Terminal',
                  style: TextStyle(
                      fontSize: 16,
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
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _bills.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          itemCount: _bills.length,
                          itemBuilder: (context, index) {
                            final b = _bills[index];
                            final itemsCount = b.items
                                .fold<int>(0, (sum, i) => sum + i.quantity);

                            return Card(
                              color: const Color(0xFF131416),
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side:
                                    const BorderSide(color: Color(0xFF2C2F36)),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(12),
                                title: Text(
                                  b.customerName,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                        'Items count: $itemsCount | Discount: \$${b.discount.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            color: Colors.grey, fontSize: 12)),
                                    if (b.notes.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text('Notes: ${b.notes}',
                                          style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 11,
                                              fontStyle: FontStyle.italic)),
                                    ],
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: theme.primaryColor,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                      ),
                                      onPressed: () {
                                        // Resume billing (deletes draft from DB & sends to cart)
                                        _saleRepo
                                            .deleteHeldBill(b.id)
                                            .then((_) {
                                          widget.onResume(b);
                                          Navigator.pop(context);
                                        }).catchError((err) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text(
                                                    'Error resuming draft: $err'),
                                                backgroundColor:
                                                    Colors.redAccent),
                                          );
                                        });
                                      },
                                      child: const Text('Resume',
                                          style: TextStyle(fontSize: 12)),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          color: Colors.redAccent, size: 20),
                                      onPressed: () => _deleteBill(b.id),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.drafts_outlined, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Text(
            'No Held Bills found',
            style: TextStyle(
                color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            'Hold a bill to temporarily save the cart draft and continue checkout with other customers.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
