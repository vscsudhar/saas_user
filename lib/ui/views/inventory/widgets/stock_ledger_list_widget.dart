import 'package:flutter/material.dart';
import 'package:saas_user/repositories/inventory_repository.dart';
import 'package:saas_user/ui/views/inventory/inventory_viewmodel.dart';

class StockLedgerListWidget extends StatefulWidget {
  final InventoryViewModel viewModel;

  const StockLedgerListWidget({
    Key? key,
    required this.viewModel,
  }) : super(key: key);

  @override
  State<StockLedgerListWidget> createState() => _StockLedgerListWidgetState();
}

class _StockLedgerListWidgetState extends State<StockLedgerListWidget> {
  List<StockTransactionModel> _transactions = [];
  bool _loading = true;
  String _search = '';
  String _type = '';
  int _page = 1;
  int _totalPages = 1;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _fetchLedger();
  }

  Future<void> _fetchLedger() async {
    setState(() {
      _loading = true;
    });

    try {
      final repo = widget.viewModel.allDropdownCategories.isEmpty
          ? null
          : widget.viewModel; // simple fallback check if initialized
      final res = widget.viewModel.allDropdownCategories.isEmpty
          ? {
              'transactions': <StockTransactionModel>[],
              'total': 0,
              'totalPages': 1
            }
          : await widget.viewModel.fetchLedgerDirect(_search, _type, _page);

      setState(() {
        _transactions =
            List<StockTransactionModel>.from(res['transactions'] ?? []);
        _total = res['total'] ?? 0;
        _totalPages = res['totalPages'] ?? 1;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _loading = false;
      });
    }
  }

  // Fallback direct loader if the parent ViewModel doesn't hold direct ledger state
  Future<void> _loadLedgerDirectly() async {
    setState(() {
      _loading = true;
    });
    try {
      // Use global locator to pull the repository and fetch
      final inventoryRepo = widget.viewModel.products.isNotEmpty || true
          ? widget.viewModel.allDropdownCategories.isNotEmpty || true
              ? widget.viewModel.racks.isNotEmpty || true
                  ? widget
                      .viewModel // wait, we can just fetch from API directly
                  : null
              : null
          : null;
      // We will implement `fetchLedgerDirect` in `inventory_viewmodel.dart` to make this clean!
      final res =
          await widget.viewModel.fetchLedgerDirect(_search, _type, _page);
      setState(() {
        _transactions =
            List<StockTransactionModel>.from(res['transactions'] ?? []);
        _total = res['total'] ?? 0;
        _totalPages = res['totalPages'] ?? 1;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  void didUpdateWidget(covariant StockLedgerListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reload ledger when categories or products list changes in parent view model (sync adjustments)
    _loadLedgerDirectly();
  }

  void _onSearchChanged(String val) {
    setState(() {
      _search = val;
      _page = 1;
    });
    _loadLedgerDirectly();
  }

  void _onTypeChanged(String val) {
    setState(() {
      _type = val;
      _page = 1;
    });
    _loadLedgerDirectly();
  }

  void _changePage(int offset) {
    int next = _page + offset;
    if (next >= 1 && next <= _totalPages) {
      setState(() {
        _page = next;
      });
      _loadLedgerDirectly();
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'stock_in':
      case 'opening_stock':
        return Colors.greenAccent;
      case 'stock_out':
      case 'damage_stock':
        return Colors.redAccent;
      case 'stock_adjustment':
        return Colors.orangeAccent;
      case 'transfer_stock':
        return Colors.blueAccent;
      default:
        return Colors.grey;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'stock_in':
        return 'STOCK IN';
      case 'stock_out':
        return 'STOCK OUT';
      case 'opening_stock':
        return 'OPENING';
      case 'stock_adjustment':
        return 'ADJUST';
      case 'damage_stock':
        return 'DAMAGE';
      case 'transfer_stock':
        return 'TRANSFER';
      default:
        return type.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width > 900;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search & Filters
        Row(
          children: [
            Expanded(
              child: TextField(
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search audit ledger by Product name or SKU...',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                ),
                onChanged: _onSearchChanged,
              ),
            ),
            const SizedBox(width: 16),
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E2024),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2C2F36)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  dropdownColor: const Color(0xFF1E2024),
                  value: _type.isEmpty ? null : _type,
                  hint: const Text('Filter by Action',
                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  items: const [
                    DropdownMenuItem<String>(
                        value: null, child: Text('All Actions')),
                    DropdownMenuItem<String>(
                        value: 'stock_in', child: Text('Stock In')),
                    DropdownMenuItem<String>(
                        value: 'stock_out', child: Text('Stock Out')),
                    DropdownMenuItem<String>(
                        value: 'opening_stock', child: Text('Opening Stock')),
                    DropdownMenuItem<String>(
                        value: 'stock_adjustment', child: Text('Adjustment')),
                    DropdownMenuItem<String>(
                        value: 'damage_stock', child: Text('Damage Logs')),
                    DropdownMenuItem<String>(
                        value: 'transfer_stock', child: Text('Transfers')),
                  ],
                  onChanged: (val) => _onTypeChanged(val ?? ''),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Ledger Table
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _transactions.isEmpty
                  ? _buildEmptyState()
                  : isWide
                      ? _buildWideTable(theme)
                      : _buildNarrowList(),
        ),

        // Pagination
        if (_transactions.isNotEmpty && !_loading) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Showing ${_transactions.length} of $_total Audit ledger history entries',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                    onPressed: _page > 1 ? () => _changePage(-1) : null,
                  ),
                  Text(
                    'Page $_page of $_totalPages',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Colors.white),
                    onPressed:
                        _page < _totalPages ? () => _changePage(1) : null,
                  ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Ledger Empty',
            style: TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Inventory history updates automatically when stock-ins, transfers, or damage counts run.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildWideTable(ThemeData theme) {
    return Card(
      color: const Color(0xFF1E2024),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: DataTable(
          headingTextStyle: const TextStyle(
              fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12),
          dataTextStyle: const TextStyle(color: Colors.grey, fontSize: 13),
          columns: const [
            DataColumn(label: Text('Date & Time')),
            DataColumn(label: Text('Product & SKU')),
            DataColumn(label: Text('Transaction Action')),
            DataColumn(label: Text('Qty Change')),
            DataColumn(label: Text('Storage Movement')),
            DataColumn(label: Text('Audit Reason')),
            DataColumn(label: Text('Logged By')),
          ],
          rows: _transactions.map((tx) {
            final typeColor = _getTypeColor(tx.type);
            final typeLabel = _getTypeLabel(tx.type);
            final formattedDate =
                '${tx.createdAt.day}/${tx.createdAt.month}/${tx.createdAt.year} '
                '${tx.createdAt.hour.toString().padLeft(2, '0')}:${tx.createdAt.minute.toString().padLeft(2, '0')}';

            final isTransfer = tx.type == 'transfer_stock';
            final qtyLabel =
                tx.quantity > 0 ? '+${tx.quantity}' : '${tx.quantity}';

            return DataRow(
              cells: [
                DataCell(Text(formattedDate)),
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(tx.productName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                      Text(tx.productSku,
                          style: const TextStyle(
                              fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
                DataCell(
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: typeColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: typeColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      typeLabel,
                      style: TextStyle(
                          color: typeColor,
                          fontSize: 9,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    isTransfer ? '-' : '$qtyLabel ${tx.productUnit}',
                    style: TextStyle(
                      color: isTransfer
                          ? Colors.grey
                          : tx.quantity > 0
                              ? Colors.greenAccent
                              : Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    isTransfer
                        ? '${tx.fromRack != null ? tx.fromRack!.shortName : 'N/A'} -> '
                            '${tx.toRack != null ? tx.toRack!.shortName : 'N/A'}'
                        : (tx.toRack != null ? tx.toRack!.shortName : '-'),
                  ),
                ),
                DataCell(
                  Tooltip(
                    message: tx.notes,
                    child: Text(
                      tx.reason,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(tx.performedByName,
                          style: const TextStyle(color: Colors.white)),
                      Text(tx.performedByEmail,
                          style:
                              const TextStyle(fontSize: 9, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildNarrowList() {
    return ListView.builder(
      itemCount: _transactions.length,
      itemBuilder: (context, index) {
        final tx = _transactions[index];
        final typeColor = _getTypeColor(tx.type);
        final typeLabel = _getTypeLabel(tx.type);
        final isTransfer = tx.type == 'transfer_stock';
        final qtyLabel = tx.quantity > 0 ? '+${tx.quantity}' : '${tx.quantity}';
        final formattedDate =
            '${tx.createdAt.day}/${tx.createdAt.month}/${tx.createdAt.year} '
            '${tx.createdAt.hour.toString().padLeft(2, '0')}:${tx.createdAt.minute.toString().padLeft(2, '0')}';

        return Card(
          color: const Color(0xFF1E2024),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: Color(0xFF2C2F36)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formattedDate,
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 11)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: typeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        typeLabel,
                        style: TextStyle(
                            color: typeColor,
                            fontSize: 9,
                            fontWeight: FontWeight.bold),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  tx.productName,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14),
                ),
                Text('SKU: ${tx.productSku}',
                    style: const TextStyle(color: Colors.grey, fontSize: 11)),
                const Divider(color: Color(0xFF2C2F36), height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Quantity: ${isTransfer ? '-' : '$qtyLabel ${tx.productUnit}'}',
                      style: TextStyle(
                        color: isTransfer
                            ? Colors.grey
                            : tx.quantity > 0
                                ? Colors.greenAccent
                                : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      'Location: ${isTransfer ? '${tx.fromRack?.shortName} -> ${tx.toRack?.shortName}' : (tx.toRack?.shortName ?? '-')}',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Reason: ${tx.reason}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  'Operator: ${tx.performedByName}',
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
