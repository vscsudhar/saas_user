import 'package:flutter/material.dart';
import 'package:saas_user/repositories/sale_repository.dart';
import 'package:saas_user/app/app.locator.dart';
import 'invoice_receipt_dialog.dart';

class SalesHistoryDialog extends StatefulWidget {
  const SalesHistoryDialog({Key? key}) : super(key: key);

  @override
  State<SalesHistoryDialog> createState() => _SalesHistoryDialogState();
}

class _SalesHistoryDialogState extends State<SalesHistoryDialog> {
  final _saleRepo = locator<SaleRepository>();

  List<SaleModel> _sales = [];
  bool _loading = true;
  String _search = '';
  String _status = '';
  int _page = 1;
  int _totalPages = 1;
  int _total = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchSales();
  }

  Future<void> _fetchSales() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final res = await _saleRepo.getSalesHistory(
        search: _search,
        status: _status,
        page: _page,
        limit: 10,
      );

      setState(() {
        _sales = List<SaleModel>.from(res['sales'] ?? []);
        _total = res['total'] ?? 0;
        _totalPages = res['totalPages'] ?? 1;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      });
    }
  }

  void _onSearchChanged(String val) {
    setState(() {
      _search = val;
      _page = 1;
    });
    _fetchSales();
  }

  void _onStatusChanged(String val) {
    setState(() {
      _status = val;
      _page = 1;
    });
    _fetchSales();
  }

  void _changePage(int offset) {
    int next = _page + offset;
    if (next >= 1 && next <= _totalPages) {
      setState(() {
        _page = next;
      });
      _fetchSales();
    }
  }

  Future<void> _processReturn(SaleModel sale) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E2024),
          title: const Text('Confirm Sales Return',
              style: TextStyle(color: Colors.white)),
          content: Text(
            'Are you sure you want to return Invoice "${sale.invoiceNo}"? This will refund all items, restore product stocks, adjust credit balances, and log stock-in audits.',
            style: const TextStyle(color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Refund Return'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() {
      _loading = true;
    });

    try {
      await _saleRepo.returnSale(sale.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Refund & stock restorations processed successfully!'),
            backgroundColor: Colors.green),
      );
      _fetchSales();
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      });
    }
  }

  void _viewInvoiceReceipt(SaleModel sale) {
    showDialog(
      context: context,
      builder: (_) => InvoiceReceiptDialog(sale: sale),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width > 900;

    return Dialog(
      backgroundColor: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Container(
        width: 820,
        height: 600,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sales Invoice & Returns History',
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
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Search and Status filters
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: TextField(
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(
                        hintText: 'Search by Invoice No or Client name...',
                        prefixIcon:
                            Icon(Icons.search, color: Colors.grey, size: 18),
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                      onChanged: _onSearchChanged,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131416),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF2C2F36)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      dropdownColor: const Color(0xFF1E2024),
                      value: _status.isEmpty ? null : _status,
                      hint: const Text('Status Filter',
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      items: const [
                        DropdownMenuItem<String>(
                            value: null, child: Text('All sales')),
                        DropdownMenuItem<String>(
                            value: 'completed', child: Text('Completed')),
                        DropdownMenuItem<String>(
                            value: 'returned',
                            child: Text('Returned / Refunded')),
                      ],
                      onChanged: (val) => _onStatusChanged(val ?? ''),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Invoices List
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _sales.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          itemCount: _sales.length,
                          itemBuilder: (context, index) {
                            final sale = _sales[index];
                            final isReturned = sale.status == 'returned';
                            final dateStr =
                                '${sale.createdAt.day}/${sale.createdAt.month}/${sale.createdAt.year}';

                            return Card(
                              color: const Color(0xFF131416),
                              margin: const EdgeInsets.only(bottom: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side:
                                    const BorderSide(color: Color(0xFF2C2F36)),
                              ),
                              child: ExpansionTile(
                                collapsedIconColor: Colors.grey,
                                iconColor: theme.primaryColor,
                                title: Row(
                                  children: [
                                    Text(
                                      sale.invoiceNo,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      dateStr,
                                      style: const TextStyle(
                                          color: Colors.grey, fontSize: 11),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '\$${sale.total.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13),
                                    ),
                                    const SizedBox(width: 16),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isReturned
                                            ? Colors.red.withOpacity(0.1)
                                            : Colors.green.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        sale.status.toUpperCase(),
                                        style: TextStyle(
                                          color: isReturned
                                              ? Colors.redAccent
                                              : Colors.greenAccent,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                subtitle: Text(
                                  'Customer: ${sale.customerName} | Items: ${sale.items.length}',
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 11),
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        // Items details list
                                        ...sale.items.map((item) {
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  '${item.name} x${item.quantity}',
                                                  style: const TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 12),
                                                ),
                                                Text(
                                                  '\$${(item.quantity * item.price).toStringAsFixed(2)}',
                                                  style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                        const Divider(
                                            color: Color(0xFF2C2F36),
                                            height: 16),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      const Color(0xFF1E2024)),
                                              icon: const Icon(Icons.print,
                                                  size: 14),
                                              label: const Text(
                                                  'View/Print Receipt',
                                                  style:
                                                      TextStyle(fontSize: 11)),
                                              onPressed: () =>
                                                  _viewInvoiceReceipt(sale),
                                            ),
                                            if (!isReturned) ...[
                                              const SizedBox(width: 8),
                                              ElevatedButton.icon(
                                                style: ElevatedButton.styleFrom(
                                                    backgroundColor: Colors.red
                                                        .withOpacity(0.15),
                                                    foregroundColor:
                                                        Colors.redAccent),
                                                icon: const Icon(Icons.undo,
                                                    size: 14),
                                                label: const Text(
                                                    'Return & Refund',
                                                    style: TextStyle(
                                                        fontSize: 11)),
                                                onPressed: () =>
                                                    _processReturn(sale),
                                              ),
                                            ]
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),

            // Pagination
            if (_sales.isNotEmpty && !_loading) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total sales count: $_total',
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left,
                            color: Colors.white, size: 20),
                        onPressed: _page > 1 ? () => _changePage(-1) : null,
                      ),
                      Text('Page $_page of $_totalPages',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.chevron_right,
                            color: Colors.white, size: 20),
                        onPressed:
                            _page < _totalPages ? () => _changePage(1) : null,
                      ),
                    ],
                  ),
                ],
              ),
            ],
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
          Icon(Icons.history, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Text('No sales records match filters.',
              style: TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }
}
