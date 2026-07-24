import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'pos_viewmodel.dart';
import 'widgets/checkout_payment_dialog.dart';
import 'widgets/invoice_receipt_dialog.dart';
import 'widgets/held_bills_list_dialog.dart';
import 'widgets/sales_history_dialog.dart';
import 'package:saas_user/repositories/inventory_repository.dart';
import 'package:saas_user/repositories/customer_repository.dart';

class PosView extends StatelessWidget {
  const PosView({Key? key}) : super(key: key);

  void _openCheckout(BuildContext context, PosViewModel viewModel) {
    if (viewModel.cart.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CheckoutPaymentDialog(
        totalAmount: viewModel.total,
        selectedCustomer: viewModel.selectedCustomer,
        onConfirm: (payments) async {
          final saleInvoice = await viewModel.processCheckout(payments);
          if (context.mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => InvoiceReceiptDialog(
                sale: saleInvoice,
                printerConnectionType: viewModel.printerConnectionType,
              ),
            );
          }
        },
      ),
    );
  }

  void _openHeldBills(BuildContext context, PosViewModel viewModel) {
    showDialog(
      context: context,
      builder: (_) => HeldBillsListDialog(
        onResume: viewModel.resumeBillDraft,
      ),
    );
  }

  void _showAddCustomerForm(BuildContext context, PosViewModel viewModel) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String group = 'retail';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E2024),
          title: const Text('Quick Register Customer',
              style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                    labelText: 'Customer Name',
                    labelStyle: TextStyle(color: Colors.grey)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    labelStyle: TextStyle(color: Colors.grey)),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                dropdownColor: const Color(0xFF1E2024),
                initialValue: group,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                    labelText: 'Customer Group',
                    labelStyle: TextStyle(color: Colors.grey)),
                items: const [
                  DropdownMenuItem(value: 'retail', child: Text('Retail')),
                  DropdownMenuItem(
                      value: 'wholesale', child: Text('Wholesale')),
                  DropdownMenuItem(value: 'vip', child: Text('VIP / Loyal')),
                ],
                onChanged: (val) {
                  if (val != null) group = val;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isNotEmpty &&
                    phoneCtrl.text.trim().isNotEmpty) {
                  viewModel.quickCreateCustomer(
                    nameCtrl.text.trim(),
                    phoneCtrl.text.trim(),
                    group,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Register'),
            ),
          ],
        );
      },
    );
  }

  void _showDiscountDialog(BuildContext context, PosViewModel viewModel) {
    final valueCtrl = TextEditingController(
        text: viewModel.discount > 0 ? viewModel.discount.toString() : '');
    String type = viewModel.discountType;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E2024),
          title: const Text('Apply Cart Discount',
              style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                dropdownColor: const Color(0xFF1E2024),
                initialValue: type,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                    labelText: 'Discount Type',
                    labelStyle: TextStyle(color: Colors.grey)),
                items: const [
                  DropdownMenuItem(
                      value: 'fixed', child: Text('Flat Cash Discount (\$')),
                  DropdownMenuItem(
                      value: 'percent', child: Text('Percentage Discount (%)')),
                ],
                onChanged: (val) {
                  if (val != null) type = val;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: valueCtrl,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Discount Value',
                    labelStyle: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                viewModel.applyDiscount(0, 'fixed');
                Navigator.pop(context);
              },
              child: const Text('Remove Discount',
                  style: TextStyle(color: Colors.redAccent)),
            ),
            ElevatedButton(
              onPressed: () {
                final val = double.tryParse(valueCtrl.text) ?? 0.0;
                viewModel.applyDiscount(val, type);
                Navigator.pop(context);
              },
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }

  void _showCouponDialog(BuildContext context, PosViewModel viewModel) {
    final codeCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E2024),
          title: const Text('Validate Coupon Promo Code',
              style: TextStyle(color: Colors.white)),
          content: TextFormField(
            controller: codeCtrl,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Coupon Code',
              labelStyle: TextStyle(color: Colors.grey),
              hintText: 'e.g. WELCOME10, SUPER5',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (codeCtrl.text.trim().isNotEmpty) {
                  viewModel.applyCoupon(codeCtrl.text.trim());
                  Navigator.pop(context);
                }
              },
              child: const Text('Validate'),
            ),
          ],
        );
      },
    );
  }

  void _showHoldDialog(BuildContext context, PosViewModel viewModel) {
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E2024),
          title: const Text('Hold Current Bill',
              style: TextStyle(color: Colors.white)),
          content: TextFormField(
            controller: notesCtrl,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Hold Notes / Benchmarking Memo',
              labelStyle: TextStyle(color: Colors.grey),
              hintText: 'e.g. Waiting for credit approval',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                viewModel.holdCurrentBill(notesCtrl.text.trim());
                Navigator.pop(context);
              },
              child: const Text('Confirm Hold'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 900;

    return ViewModelBuilder<PosViewModel>.reactive(
      viewModelBuilder: () => PosViewModel(),
      onViewModelReady: (viewModel) => viewModel.init(),
      builder: (context, viewModel, child) {
        if (viewModel.isBusy) {
          return const Scaffold(
            backgroundColor: Color(0xFF131416),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final mainContent = Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // LEFT PANEL: Product catalog search & select
            Expanded(
              flex: 7,
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Search and Scan controls
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText:
                                  'Search products by Name, SKU, or Barcode...',
                              prefixIcon:
                                  Icon(Icons.search, color: Colors.grey),
                            ),
                            onChanged: viewModel.setSearch,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Simulated scan trigger
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E2024),
                            side: const BorderSide(color: Color(0xFF2C2F36)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                          onPressed: () {
                            // Prompt mock barcode input scanner
                            final barcodeCtrl = TextEditingController();
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  backgroundColor: const Color(0xFF1E2024),
                                  title: const Text('Simulate Barcode Scan',
                                      style: TextStyle(color: Colors.white)),
                                  content: TextFormField(
                                    controller: barcodeCtrl,
                                    autofocus: true,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                      labelText: 'Scan barcode text',
                                      labelStyle: TextStyle(color: Colors.grey),
                                    ),
                                    onFieldSubmitted: (val) {
                                      viewModel.handleBarcodeScan(val);
                                      Navigator.pop(context);
                                    },
                                  ),
                                  actions: [
                                    ElevatedButton(
                                      onPressed: () {
                                        viewModel.handleBarcodeScan(
                                            barcodeCtrl.text);
                                        Navigator.pop(context);
                                      },
                                      child: const Text('Scan'),
                                    )
                                  ],
                                );
                              },
                            );
                          },
                          icon: const Icon(Icons.qr_code_scanner,
                              color: Colors.greenAccent, size: 20),
                          label: const Text('Scan Item',
                              style: TextStyle(color: Colors.white)),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E2024),
                            side: const BorderSide(color: Color(0xFF2C2F36)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (_) => const SalesHistoryDialog(),
                            );
                          },
                          icon: const Icon(Icons.history,
                              color: Colors.blueAccent, size: 20),
                          label: const Text('Sales History',
                              style: TextStyle(color: Colors.white)),
                        ),
                        const SizedBox(width: 8),
                        // Realtime connected printer selector widget
                        Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E2024),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF2C2F36)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                viewModel.printerConnectionType == 'None'
                                    ? Icons.error_outline
                                    : (viewModel.printerConnectionType == 'Wired'
                                        ? Icons.usb
                                        : Icons.bluetooth),
                                color: viewModel.printerConnectionType == 'None'
                                    ? Colors.redAccent
                                    : (viewModel.printerConnectionType == 'Wired'
                                        ? Colors.green
                                        : Colors.blue),
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  dropdownColor: const Color(0xFF1E2024),
                                  value: viewModel.printerConnectionType,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'Wired',
                                      child: Text('Wired USB',
                                          style: TextStyle(color: Colors.white)),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Bluetooth',
                                      child: Text('Bluetooth',
                                          style: TextStyle(color: Colors.white)),
                                    ),
                                    DropdownMenuItem(
                                      value: 'None',
                                      child: Text('No Printer',
                                          style: TextStyle(color: Colors.redAccent)),
                                    ),
                                  ],
                                  onChanged: (val) {
                                    if (val != null) {
                                      viewModel.setPrinterConnectionType(val);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Category filters list
                    SizedBox(
                      height: 38,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildCategoryChip(
                            title: 'All Products',
                            isSelected: viewModel.selectedCategoryId.isEmpty,
                            onTap: () => viewModel.setCategoryFilter(''),
                            theme: theme,
                          ),
                          ...viewModel.categories.map((c) {
                            return _buildCategoryChip(
                              title: c.name,
                              isSelected: viewModel.selectedCategoryId == c.id,
                              onTap: () => viewModel.setCategoryFilter(c.id),
                              theme: theme,
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Products catalog grid
                    Expanded(
                      child: viewModel.products.isEmpty
                          ? _buildCatalogEmptyState()
                          : GridView.builder(
                              itemCount: viewModel.products.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: isWide ? 4 : 2,
                                childAspectRatio: 0.8,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemBuilder: (context, index) {
                                final p = viewModel.products[index];
                                final isLow = p.stock <= p.minStock;
                                final isOut = p.stock == 0;

                                return Card(
                                  color: const Color(0xFF1E2024),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(
                                      color: isOut
                                          ? Colors.redAccent.withOpacity(0.3)
                                          : const Color(0xFF2C2F36),
                                    ),
                                  ),
                                  child: InkWell(
                                    onTap: () => viewModel.addToCart(p),
                                    borderRadius: BorderRadius.circular(10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        // Product image layout
                                        Expanded(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withOpacity(0.01),
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                      top: Radius.circular(10)),
                                            ),
                                            alignment: Alignment.center,
                                            child: p.images.isNotEmpty
                                                ? ClipRRect(
                                                    borderRadius:
                                                        const BorderRadius
                                                            .vertical(
                                                            top:
                                                                Radius.circular(
                                                                    10)),
                                                    child: Image.network(
                                                        p.images.first,
                                                        fit: BoxFit.cover,
                                                        errorBuilder: (_, __,
                                                                ___) =>
                                                            const Icon(
                                                                Icons.image,
                                                                color: Colors
                                                                    .grey)),
                                                  )
                                                : const Icon(
                                                    Icons.inventory_2_outlined,
                                                    color: Colors.grey,
                                                    size: 28),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                p.name,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                    color: Colors.white),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(p.sku,
                                                  style: const TextStyle(
                                                      fontSize: 10,
                                                      color: Colors.grey)),
                                              const SizedBox(height: 6),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    '\$${p.sellingPrice.toStringAsFixed(2)}',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            theme.primaryColor,
                                                        fontSize: 13),
                                                  ),
                                                  Text(
                                                    isOut
                                                        ? 'OUT'
                                                        : '${p.stock} ${p.unit}',
                                                    style: TextStyle(
                                                      color: isOut
                                                          ? Colors.redAccent
                                                          : isLow
                                                              ? Colors
                                                                  .orangeAccent
                                                              : Colors
                                                                  .greenAccent,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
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
            ),

            // RIGHT PANEL: Cart & billing calculations
            Expanded(
              flex: 4,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2024),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF2C2F36)),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Customer select and quick add row
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF131416),
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: const Color(0xFF2C2F36)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<CustomerModel>(
                                dropdownColor: const Color(0xFF1E2024),
                                value: viewModel.selectedCustomer,
                                hint: const Text('Walk-in Customer (Default)',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 13)),
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 13),
                                items: [
                                  const DropdownMenuItem<CustomerModel>(
                                    value: null,
                                    child: Text('Walk-in Client',
                                        style: TextStyle(color: Colors.grey)),
                                  ),
                                  ...viewModel.customers.map((c) {
                                    return DropdownMenuItem<CustomerModel>(
                                      value: c,
                                      child: Text(c.name),
                                    );
                                  }).toList(),
                                ],
                                onChanged: viewModel.selectCustomer,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          style: IconButton.styleFrom(
                            backgroundColor:
                                theme.primaryColor.withOpacity(0.15),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: Icon(Icons.person_add_alt_1,
                              color: theme.primaryColor, size: 20),
                          onPressed: () =>
                              _showAddCustomerForm(context, viewModel),
                          tooltip: 'Quick Register Customer',
                        ),
                      ],
                    ),
                    const Divider(color: Color(0xFF2C2F36), height: 24),

                    // Cart item List
                    Expanded(
                      child: viewModel.cart.isEmpty
                          ? _buildCartEmptyState()
                          : ListView.builder(
                              itemCount: viewModel.cart.length,
                              itemBuilder: (context, index) {
                                final item = viewModel.cart[index];
                                final ProductModel p = item['product'];
                                final int qty = item['quantity'];

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              p.name,
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '\$${p.sellingPrice.toStringAsFixed(2)} / ${p.unit}',
                                              style: const TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 11),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Quantity adjustment buttons
                                      Row(
                                        children: [
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            icon: const Icon(
                                                Icons.remove_circle_outline,
                                                color: Colors.grey,
                                                size: 20),
                                            onPressed: () => viewModel
                                                .updateQuantity(p.id, -1),
                                          ),
                                          Text('$qty',
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold)),
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            icon: const Icon(
                                                Icons.add_circle_outline,
                                                color: Colors.grey,
                                                size: 20),
                                            onPressed: () => viewModel
                                                .updateQuantity(p.id, 1),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '\$${(qty * p.sellingPrice).toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline,
                                            color: Colors.redAccent, size: 18),
                                        onPressed: () =>
                                            viewModel.removeFromCart(p.id),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    const Divider(color: Color(0xFF2C2F36), height: 24),

                    // Discounts & Coupons action triggers
                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.02),
                              side: const BorderSide(color: Color(0xFF2C2F36)),
                            ),
                            icon: const Icon(Icons.loyalty_outlined, size: 16),
                            label: Text(
                              viewModel.discount > 0
                                  ? 'Discount: Active'
                                  : 'Discount',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                            ),
                            onPressed: () =>
                                _showDiscountDialog(context, viewModel),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.02),
                              side: const BorderSide(color: Color(0xFF2C2F36)),
                            ),
                            icon: const Icon(Icons.confirmation_number_outlined,
                                size: 16),
                            label: Text(
                              viewModel.couponCode.isNotEmpty
                                  ? 'Coupon: ${viewModel.couponCode}'
                                  : 'Promo Coupon',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onPressed: () =>
                                _showCouponDialog(context, viewModel),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Sum values layout
                    _buildSummaryRow('Subtotal',
                        '\$${viewModel.subtotal.toStringAsFixed(2)}'),
                    if (viewModel.discountAmount > 0)
                      _buildSummaryRow(
                        'Discount ${viewModel.discountType == 'percent' ? '(${viewModel.discount.toInt()}%)' : ''}',
                        '-\$${viewModel.discountAmount.toStringAsFixed(2)}',
                        isRed: true,
                      ),
                    _buildSummaryRow('Tax (GST ${viewModel.taxRate * 100}%)',
                        '\$${viewModel.taxAmount.toStringAsFixed(2)}'),
                    const Divider(color: Color(0xFF2C2F36), height: 16),
                    _buildSummaryRow('Grand Total',
                        '\$${viewModel.total.toStringAsFixed(2)}',
                        isTotal: true, theme: theme),
                    const SizedBox(height: 20),

                    // Action buttons (Hold, Resume, Checkout)
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.delete_sweep_outlined,
                              color: Colors.redAccent),
                          onPressed: viewModel.clearCart,
                          tooltip: 'Clear Cart',
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.drafts_outlined,
                              color: Colors.orangeAccent),
                          onPressed: viewModel.cart.isEmpty
                              ? null
                              : () => _showHoldDialog(context, viewModel),
                          tooltip: 'Hold Bill',
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.restore_page_outlined,
                              color: Colors.blueAccent),
                          onPressed: () => _openHeldBills(context, viewModel),
                          tooltip: 'Resume Held Bills',
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: viewModel.cart.isEmpty
                                ? null
                                : () => _openCheckout(context, viewModel),
                            child: const Text('PROCEED TO CHECKOUT',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

        return Scaffold(
          backgroundColor: const Color(0xFF131416),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: mainContent,
          ),
        );
      },
    );
  }

  Widget _buildCategoryChip({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryColor : const Color(0xFF1E2024),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? theme.primaryColor : const Color(0xFF2C2F36),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildCatalogEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_outlined, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Text('No products matched your filters',
              style: TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildCartEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Text('Terminal cart is empty',
              style: TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String title,
    String value, {
    bool isRed = false,
    bool isTotal = false,
    ThemeData? theme,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isTotal ? Colors.white : Colors.grey,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 14 : 12,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isTotal
                  ? (theme != null ? theme.primaryColor : Colors.white)
                  : (isRed ? Colors.redAccent : Colors.white70),
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 20 : 13,
            ),
          ),
        ],
      ),
    );
  }
}
