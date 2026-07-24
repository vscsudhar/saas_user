import 'package:flutter/material.dart';
import 'package:saas_user/repositories/inventory_repository.dart';
import 'package:saas_user/ui/views/inventory/inventory_viewmodel.dart';
import 'add_edit_product_dialog.dart';
import 'assign_product_dialog.dart';
import 'barcode_widget.dart';
import 'barcode_scanner_dialog.dart';
import 'stock_action_dialog.dart';

class ProductListWidget extends StatelessWidget {
  final InventoryViewModel viewModel;
  final VoidCallback? onNavigateToSubscription;

  const ProductListWidget({
    Key? key,
    required this.viewModel,
    this.onNavigateToSubscription,
  }) : super(key: key);

  void _openAddEditProduct(BuildContext context, {ProductModel? product}) {
    if (product == null && viewModel.productTotal >= viewModel.productLimit) {
      _showUpgradePopup(context);
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddEditProductDialog(
        product: product,
        categories: viewModel.allDropdownCategories,
        racks: viewModel.allDropdownRacks,
        onSave: viewModel.saveProduct,
      ),
    );
  }

  void _showUpgradePopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF1E2024),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF2C2F36)),
        ),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
            SizedBox(width: 12),
            Text('Upgrade Required',
                style: TextStyle(color: Colors.white, fontSize: 18)),
          ],
        ),
        content: Text(
          'Your active plan is limited to ${viewModel.productLimit} products. To add more products, please upgrade your subscription plan.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              if (onNavigateToSubscription != null) {
                onNavigateToSubscription!();
              }
            },
            child: const Text('UPGRADE NOW'),
          ),
        ],
      ),
    );
  }

  void _openStockAction(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => StockActionDialog(
        product: product,
        racks: viewModel.allDropdownRacks,
        onProcess: viewModel.processStockTransaction,
      ),
    );
  }

  void _openAssignRack(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AssignProductDialog(
        product: product,
        racks: viewModel.allDropdownRacks,
        onAssign: viewModel.assignProductRack,
      ),
    );
  }

  void _openBarcodeScanner(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => BarcodeScannerDialog(
        products: viewModel.products,
        onProductFound: (prod) {
          // Open edit directly on scanned product
          _openAddEditProduct(context, product: prod);
        },
      ),
    );
  }

  void _showBarcodePrint(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E2024),
          title: Text('Barcode Label: ${product.name}',
              style: const TextStyle(color: Colors.white, fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              BarcodeWidget(
                barcode: product.barcode,
                height: 80,
                width: 220,
                color: Colors.white,
              ),
              const SizedBox(height: 16),
              const Text(
                'Ready to send to label thermal printer. Fits standard 50mm x 25mm label dimensions.',
                style: TextStyle(color: Colors.grey, fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.print, size: 16),
              label: const Text('Print Label'),
              onPressed: () {
                // Simulate print trigger
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'Print job sent to system default label printer!')),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width > 900;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search & Controls Row
        Row(
          children: [
            Expanded(
              flex: 3,
              child: TextField(
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search products by Name, SKU, or Barcode...',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                ),
                onChanged: viewModel.setProductSearch,
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.qr_code_scanner,
                  color: Colors.white, size: 28),
              onPressed: () => _openBarcodeScanner(context),
              tooltip: 'Simulate Barcode Scan',
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => _openAddEditProduct(context),
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Add Product'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Filter chips row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                backgroundColor: const Color(0xFF1E2024),
                selectedColor: theme.primaryColor.withOpacity(0.2),
                checkmarkColor: theme.primaryColor,
                labelStyle: TextStyle(
                  color: viewModel.lowStockFilter
                      ? theme.primaryColor
                      : Colors.grey,
                  fontSize: 12,
                ),
                label: const Text('Low Stock Alert'),
                selected: viewModel.lowStockFilter,
                onSelected: (_) => viewModel.toggleLowStockFilter(),
              ),
              const SizedBox(width: 8),
              FilterChip(
                backgroundColor: const Color(0xFF1E2024),
                selectedColor: Colors.redAccent.withOpacity(0.2),
                checkmarkColor: Colors.redAccent,
                labelStyle: TextStyle(
                  color: viewModel.outOfStockFilter
                      ? Colors.redAccent
                      : Colors.grey,
                  fontSize: 12,
                ),
                label: const Text('Out of Stock'),
                selected: viewModel.outOfStockFilter,
                onSelected: (_) => viewModel.toggleOutOfStockFilter(),
              ),
              const SizedBox(width: 12),
              // Category filter dropdown inside filter bar
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2024),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF2C2F36)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    dropdownColor: const Color(0xFF1E2024),
                    value: viewModel.selectedCategoryFilter.isEmpty
                        ? null
                        : viewModel.selectedCategoryFilter,
                    hint: const Text('Filter by Category',
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('All Categories'),
                      ),
                      ...viewModel.allDropdownCategories.map((c) {
                        return DropdownMenuItem<String>(
                          value: c.id,
                          child: Text(c.name),
                        );
                      }).toList()
                    ],
                    onChanged: (val) => viewModel.setCategoryFilter(val ?? ''),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Rack filter dropdown inside filter bar
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2024),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF2C2F36)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    dropdownColor: const Color(0xFF1E2024),
                    value: viewModel.selectedRackFilter.isEmpty
                        ? null
                        : viewModel.selectedRackFilter,
                    hint: const Text('Filter by Location',
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('All Locations'),
                      ),
                      ...viewModel.allDropdownRacks.map((r) {
                        return DropdownMenuItem<String>(
                          value: r.id,
                          child: Text(r.shortName),
                        );
                      }).toList()
                    ],
                    onChanged: (val) => viewModel.setRackFilter(val ?? ''),
                  ),
                ),
              ),
              if (viewModel.lowStockFilter ||
                  viewModel.outOfStockFilter ||
                  viewModel.selectedCategoryFilter.isNotEmpty ||
                  viewModel.selectedRackFilter.isNotEmpty ||
                  viewModel.productSearch.isNotEmpty) ...[
                const SizedBox(width: 12),
                TextButton.icon(
                  onPressed: viewModel.resetProductFilters,
                  icon: const Icon(Icons.clear, size: 16, color: Colors.grey),
                  label: const Text('Reset',
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                )
              ]
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Product Table Grid
        Expanded(
          child: viewModel.products.isEmpty
              ? _buildEmptyState()
              : isWide
                  ? _buildWideTable(context, theme)
                  : _buildNarrowList(context, theme),
        ),

        // Pagination controls
        if (viewModel.products.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Showing ${viewModel.products.length} of ${viewModel.productTotal} Products',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                    onPressed: viewModel.productPage > 1
                        ? () => viewModel.changeProductPage(-1)
                        : null,
                  ),
                  Text(
                    'Page ${viewModel.productPage} of ${viewModel.productTotalPages}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Colors.white),
                    onPressed:
                        viewModel.productPage < viewModel.productTotalPages
                            ? () => viewModel.changeProductPage(1)
                            : null,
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
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No Products Found',
            style: TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Try clearing filters, search terms, or create a new inventory product.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildWideTable(BuildContext context, ThemeData theme) {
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
            DataColumn(label: Text('Product & SKU')),
            DataColumn(label: Text('Category')),
            DataColumn(label: Text('Price (Buy/Sell)')),
            DataColumn(label: Text('Stock')),
            DataColumn(label: Text('Storage Bin')),
            DataColumn(label: Text('Barcode')),
            DataColumn(label: Text('Actions')),
          ],
          rows: viewModel.products.map((product) {
            final isLowStock = product.stock <= product.minStock;
            final isOut = product.stock == 0;

            return DataRow(
              cells: [
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.03),
                          borderRadius: BorderRadius.circular(6),
                          image: product.images.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(product.images.first),
                                  fit: BoxFit.cover)
                              : null,
                        ),
                        child: product.images.isEmpty
                            ? const Icon(Icons.shopping_bag_outlined,
                                size: 16, color: Colors.grey)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(product.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                          Text(product.sku,
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),
                DataCell(
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(product.categoryName,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                ),
                DataCell(
                  Text(
                      '\$${product.purchasePrice.toStringAsFixed(2)} / \$${product.sellingPrice.toStringAsFixed(2)}'),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${product.stock} ${product.unit}',
                        style: TextStyle(
                          color: isOut
                              ? Colors.redAccent
                              : isLowStock
                                  ? Colors.orangeAccent
                                  : Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (isLowStock) ...[
                        const SizedBox(width: 6),
                        Icon(
                          isOut
                              ? Icons.error_outline
                              : Icons.warning_amber_rounded,
                          color: isOut ? Colors.redAccent : Colors.orangeAccent,
                          size: 14,
                        ),
                      ]
                    ],
                  ),
                ),
                DataCell(
                  Text(
                      product.rack != null
                          ? product.rack!.shortName
                          : 'Not Assigned',
                      style: TextStyle(
                          color: product.rack != null
                              ? Colors.white
                              : Colors.grey)),
                ),
                DataCell(
                  product.barcode.isNotEmpty
                      ? InkWell(
                          onTap: () => _showBarcodePrint(context, product),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.qr_code_2,
                                  size: 16, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(product.barcode,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      decoration: TextDecoration.underline)),
                            ],
                          ),
                        )
                      : const Text('None',
                          style: TextStyle(color: Colors.grey)),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined,
                            color: Colors.blueAccent, size: 18),
                        onPressed: () =>
                            _openAddEditProduct(context, product: product),
                        tooltip: 'Edit Product',
                      ),
                      IconButton(
                        icon: const Icon(Icons.swap_vert,
                            color: Colors.greenAccent, size: 18),
                        onPressed: () => _openStockAction(context, product),
                        tooltip: 'Adjust / Transfer Stock',
                      ),
                      IconButton(
                        icon: const Icon(Icons.shelves,
                            color: Colors.orangeAccent, size: 18),
                        onPressed: () => _openAssignRack(context, product),
                        tooltip: 'Assign Storage Bin',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.redAccent, size: 18),
                        onPressed: () => _confirmDelete(context, product),
                        tooltip: 'Delete Product',
                      ),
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

  Widget _buildNarrowList(BuildContext context, ThemeData theme) {
    return ListView.builder(
      itemCount: viewModel.products.length,
      itemBuilder: (context, index) {
        final product = viewModel.products[index];
        final isLowStock = product.stock <= product.minStock;
        final isOut = product.stock == 0;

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
                    Expanded(
                      child: Text(
                        product.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(product.categoryName,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 10)),
                    )
                  ],
                ),
                const SizedBox(height: 4),
                Text('SKU: ${product.sku}',
                    style: const TextStyle(color: Colors.grey, fontSize: 11)),
                const Divider(color: Color(0xFF2C2F36), height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Price: \$${product.sellingPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13),
                    ),
                    Text(
                      'Stock: ${product.stock} ${product.unit}',
                      style: TextStyle(
                        color: isOut
                            ? Colors.redAccent
                            : isLowStock
                                ? Colors.orangeAccent
                                : Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Storage Bin: ${product.rack != null ? product.rack!.displayName : 'Not Assigned'}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (product.barcode.isNotEmpty) ...[
                      TextButton.icon(
                        icon: const Icon(Icons.qr_code, size: 16),
                        label: const Text('Barcode',
                            style: TextStyle(fontSize: 12)),
                        onPressed: () => _showBarcodePrint(context, product),
                      ),
                      const SizedBox(width: 8),
                    ],
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          color: Colors.blueAccent, size: 20),
                      onPressed: () =>
                          _openAddEditProduct(context, product: product),
                    ),
                    IconButton(
                      icon: const Icon(Icons.swap_vert,
                          color: Colors.greenAccent, size: 20),
                      onPressed: () => _openStockAction(context, product),
                      tooltip: 'Adjust / Transfer Stock',
                    ),
                    IconButton(
                      icon: const Icon(Icons.shelves,
                          color: Colors.orangeAccent, size: 20),
                      onPressed: () => _openAssignRack(context, product),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent, size: 20),
                      onPressed: () => _confirmDelete(context, product),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E2024),
          title: const Text('Delete Product',
              style: TextStyle(color: Colors.white)),
          content: Text(
            'Are you sure you want to delete product "${product.name}"? This action cannot be undone.',
            style: const TextStyle(color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                viewModel.deleteProduct(product.id);
                Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
