import 'package:flutter/material.dart';
import 'package:saas_user/repositories/customer_repository.dart';
import 'package:saas_user/repositories/sale_repository.dart';
import 'package:saas_user/app/app.locator.dart';

class InvoiceReceiptDialog extends StatefulWidget {
  final SaleModel sale;
  final String printerConnectionType;

  const InvoiceReceiptDialog({
    Key? key,
    required this.sale,
    this.printerConnectionType = 'Bluetooth',
  }) : super(key: key);

  @override
  State<InvoiceReceiptDialog> createState() => _InvoiceReceiptDialogState();
}

class _InvoiceReceiptDialogState extends State<InvoiceReceiptDialog> {
  final _saleRepo = locator<SaleRepository>();
  final _customerRepo = locator<CustomerRepository>();

  String _format = 'thermal'; // 'thermal' or 'a4'
  String _html = '';
  bool _loading = true;
  String _customerPhone = '';

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();

  bool _sendingEmail = false;
  bool _sendingWhatsapp = false;

  @override
  void initState() {
    super.initState();
    _loadInvoice();
    _fetchCustomerPhone();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  Future<void> _fetchCustomerPhone() async {
    if (widget.sale.customerId != null && widget.sale.customerId!.isNotEmpty) {
      try {
        final customers = await _customerRepo.getAllCustomers();
        final match =
            customers.firstWhere((c) => c.id == widget.sale.customerId);
        setState(() {
          _customerPhone = match.phone;
          if (_whatsappController.text.isEmpty) {
            _whatsappController.text = match.phone;
          }
        });
      } catch (_) {}
    }
  }

  bool _hasAutoPrinted = false;

  Future<void> _loadInvoice() async {
    setState(() {
      _loading = true;
    });

    try {
      final code = await _saleRepo.getHtmlInvoice(widget.sale.id, _format);
      setState(() {
        _html = code;
        _loading = false;
      });
      if (!_hasAutoPrinted) {
        _hasAutoPrinted = true;
        _autoPrint();
      }
    } catch (_) {
      setState(() {
        _loading = false;
      });
    }
  }

  void _autoPrint() {
    if (widget.printerConnectionType == 'None') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Receipt Printer offline. Please share the receipt via WhatsApp/Email.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Invoice ${widget.sale.invoiceNo} successfully queued to local ${widget.printerConnectionType} $_format printer!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _simulatePrint() {
    if (widget.printerConnectionType == 'None') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Cannot print. Printer is disconnected (Offline).'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Invoice ${widget.sale.invoiceNo} successfully queued to local ${widget.printerConnectionType} $_format printer!'),
        backgroundColor: Colors.green,
      ),
    );
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _simulatePdfDownload() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'PDF invoice exported! File saved as ${widget.sale.invoiceNo}.pdf inside Downloads folder.'),
        backgroundColor: Colors.green,
      ),
    );
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  Future<void> _simulateEmailSend() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    setState(() {
      _sendingEmail = true;
    });

    await Future.delayed(const Duration(milliseconds: 800));

    setState(() {
      _sendingEmail = false;
      _emailController.clear();
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Full A4 PDF Invoice successfully dispatched to $email!'),
          backgroundColor: Colors.blueAccent,
        ),
      );
    }
  }

  Future<void> _simulateWhatsappSend() async {
    final phone = _whatsappController.text.trim();
    if (phone.isEmpty) return;

    setState(() {
      _sendingWhatsapp = true;
    });

    await Future.delayed(const Duration(milliseconds: 800));

    setState(() {
      _sendingWhatsapp = false;
      _whatsappController.clear();
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Simulated receipt link dispatched to $phone via WhatsApp API!'),
          backgroundColor: Colors.teal,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isThermal = _format == 'thermal';

    return Dialog(
      backgroundColor: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Container(
        width: 780,
        height: 640,
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            // Left column: Interactive layout preview
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Invoice Receipt Preview',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      // Format toggle tab
                      Container(
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFF131416),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _format = 'thermal';
                                });
                                _loadInvoice();
                              },
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isThermal
                                      ? theme.primaryColor
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Thermal Receipt',
                                  style: TextStyle(
                                    color:
                                        isThermal ? Colors.white : Colors.grey,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _format = 'a4';
                                });
                                _loadInvoice();
                              },
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: !isThermal
                                      ? theme.primaryColor
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'A4 Invoice',
                                  style: TextStyle(
                                    color:
                                        !isThermal ? Colors.white : Colors.grey,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Invoice Content Container
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF2C2F36)),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: _loading
                          ? const Center(child: CircularProgressIndicator())
                          : SingleChildScrollView(
                              child: isThermal
                                  ? _buildThermalWidgetPreview()
                                  : _buildA4WidgetPreview(),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),

            // Right column: Print triggers & simulated sharing actions
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'RECEIPT ACTIONS',
                    style: TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Connection Status Widget
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: widget.printerConnectionType == 'None'
                          ? Colors.redAccent.withOpacity(0.1)
                          : (widget.printerConnectionType == 'Wired'
                              ? Colors.green.withOpacity(0.1)
                              : Colors.blue.withOpacity(0.1)),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: widget.printerConnectionType == 'None'
                            ? Colors.redAccent
                            : (widget.printerConnectionType == 'Wired'
                                ? Colors.green
                                : Colors.blue),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          widget.printerConnectionType == 'None'
                              ? Icons.error_outline
                              : (widget.printerConnectionType == 'Wired'
                                  ? Icons.usb
                                  : Icons.bluetooth),
                          color: widget.printerConnectionType == 'None'
                              ? Colors.redAccent
                              : (widget.printerConnectionType == 'Wired'
                                  ? Colors.green
                                  : Colors.blue),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.printerConnectionType == 'None'
                                ? 'Printer: Disconnected (Offline)'
                                : 'Printer: Connected (${widget.printerConnectionType})',
                            style: TextStyle(
                              color: widget.printerConnectionType == 'None'
                                  ? Colors.redAccent
                                  : Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (widget.printerConnectionType == 'None') ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orangeAccent.withOpacity(0.5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.share, color: Colors.orangeAccent, size: 16),
                              SizedBox(width: 8),
                              Text(
                                'Printer Offline',
                                style: TextStyle(
                                  color: Colors.orangeAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _customerPhone.isNotEmpty
                                ? 'Share receipt link with customer on WhatsApp: $_customerPhone'
                                : 'Share receipt link. Enter customer mobile number below.',
                            style: const TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                          const SizedBox(height: 8),
                          if (_customerPhone.isNotEmpty)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                ),
                                onPressed: _sendingWhatsapp ? null : _simulateWhatsappSend,
                                icon: const Icon(Icons.send, size: 14),
                                label: const Text('Share to Customer WhatsApp', style: TextStyle(fontSize: 11)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],

                  // Print options
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _simulatePrint,
                    icon: const Icon(Icons.print),
                    label: Text(
                        'Print ${isThermal ? 'Thermal (80mm)' : 'A4 Invoice'}'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Color(0xFF2C2F36)),
                    ),
                    onPressed: _simulatePdfDownload,
                    icon: const Icon(Icons.download, color: Colors.white),
                    label: const Text('Download PDF Invoice',
                        style: TextStyle(color: Colors.white)),
                  ),
                  const Divider(color: Color(0xFF2C2F36), height: 32),

                  const Text(
                    'DISPATCH TO CLIENT',
                    style: TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Email input
                  const Text('Email Address',
                      style: TextStyle(color: Colors.grey, fontSize: 11)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: TextFormField(
                            controller: _emailController,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                            decoration: InputDecoration(
                              hintText: 'john@example.com',
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              enabledBorder: OutlineInputBorder(
                                borderSide:
                                    const BorderSide(color: Color(0xFF2C2F36)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide:
                                    BorderSide(color: theme.primaryColor),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 38,
                        child: ElevatedButton(
                          onPressed: _sendingEmail ? null : _simulateEmailSend,
                          child: _sendingEmail
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Send',
                                  style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // WhatsApp input
                  const Text('WhatsApp Mobile Phone',
                      style: TextStyle(color: Colors.grey, fontSize: 11)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: TextFormField(
                            controller: _whatsappController,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                            decoration: InputDecoration(
                              hintText: '+1 555-0199',
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              enabledBorder: OutlineInputBorder(
                                borderSide:
                                    const BorderSide(color: Color(0xFF2C2F36)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide:
                                    BorderSide(color: theme.primaryColor),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 38,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal),
                          onPressed:
                              _sendingWhatsapp ? null : _simulateWhatsappSend,
                          child: _sendingWhatsapp
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Send',
                                  style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Divider(color: Color(0xFF2C2F36), height: 24),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.05),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Done & Close Terminal'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fallback visual widget representations of invoices to match print formats natively and look spectacular
  Widget _buildThermalWidgetPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: Column(
            children: [
              Text('SAAS POS TERMINAL',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black)),
              Text('RECEIPT RECORD',
                  style: TextStyle(fontSize: 12, color: Colors.black)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildReceiptDashedDivider(),
        Text('Invoice No: ${widget.sale.invoiceNo}',
            style: const TextStyle(color: Colors.black, fontSize: 12)),
        Text(
            'Date: ${widget.sale.createdAt.day}/${widget.sale.createdAt.month}/${widget.sale.createdAt.year} ${widget.sale.createdAt.hour}:${widget.sale.createdAt.minute}',
            style: const TextStyle(color: Colors.black, fontSize: 11)),
        Text('Cashier: ${widget.sale.performedByName}',
            style: const TextStyle(color: Colors.black, fontSize: 11)),
        Text('Customer: ${widget.sale.customerName}',
            style: const TextStyle(color: Colors.black, fontSize: 11)),
        _buildReceiptDashedDivider(),

        // Items Table
        Table(
          columnWidths: const {
            0: FlexColumnWidth(4),
            1: FlexColumnWidth(1),
            2: FlexColumnWidth(2),
            3: FlexColumnWidth(2),
          },
          children: [
            const TableRow(
              children: [
                Text('Item',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 11)),
                Text('Qty',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 11),
                    textAlign: TextAlign.center),
                Text('Price',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 11),
                    textAlign: TextAlign.right),
                Text('Total',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 11),
                    textAlign: TextAlign.right),
              ],
            ),
            ...widget.sale.items.map((item) {
              return TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text('${item.name}\n(${item.sku})',
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 10)),
                  ),
                  Text('${item.quantity}',
                      style: const TextStyle(color: Colors.black, fontSize: 11),
                      textAlign: TextAlign.center),
                  Text('\$${item.price.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.black, fontSize: 11),
                      textAlign: TextAlign.right),
                  Text('\$${(item.quantity * item.price).toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.black, fontSize: 11),
                      textAlign: TextAlign.right),
                ],
              );
            }).toList(),
          ],
        ),
        _buildReceiptDashedDivider(),

        // Sums
        Align(
          alignment: Alignment.centerRight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Subtotal: \$${widget.sale.subtotal.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.black, fontSize: 11)),
              if (widget.sale.discount > 0)
                Text('Discount: -\$${widget.sale.discount.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.black, fontSize: 11)),
              Text('Tax (GST): \$${widget.sale.tax.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.black, fontSize: 11)),
              const SizedBox(height: 4),
              Text(
                'Grand Total: \$${widget.sale.total.toStringAsFixed(2)}',
                style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
              ),
            ],
          ),
        ),
        _buildReceiptDashedDivider(),

        // Payments
        const Text('Payments Received:',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: 11)),
        const SizedBox(height: 4),
        ...widget.sale.payments.map((p) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(p.method.toUpperCase(),
                  style: const TextStyle(color: Colors.black54, fontSize: 11)),
              Text('\$${p.amount.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.black, fontSize: 11)),
            ],
          );
        }).toList(),
        _buildReceiptDashedDivider(),
        const Center(
          child: Text('THANK YOU FOR VISITING US!',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  color: Colors.black)),
        ),
      ],
    );
  }

  Widget _buildA4WidgetPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SAAS CORPORATE SYSTEM',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black)),
                Text('Sales Invoice Receipt',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('INVOICE',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: themeColor)),
                Text('No: ${widget.sale.invoiceNo}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 13)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Details banner
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CLIENT PROFILE DETAILS',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            color: Colors.grey)),
                    const SizedBox(height: 6),
                    Text('Name: ${widget.sale.customerName}',
                        style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('OPERATOR LOG',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            color: Colors.grey)),
                    const SizedBox(height: 6),
                    Text('Cashier: ${widget.sale.performedByName}',
                        style:
                            const TextStyle(color: Colors.black, fontSize: 12)),
                    Text('Status: ${widget.sale.status.toUpperCase()}',
                        style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Items Table
        Table(
          columnWidths: const {
            0: FlexColumnWidth(5),
            1: FlexColumnWidth(1),
            2: FlexColumnWidth(2),
            3: FlexColumnWidth(2),
          },
          children: [
            TableRow(
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                border: Border(
                    bottom: BorderSide(color: Colors.grey.shade400, width: 2)),
              ),
              children: const [
                Padding(
                  padding: EdgeInsets.all(6),
                  child: Text('Product & SKU Description',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 11)),
                ),
                Padding(
                  padding: EdgeInsets.all(6),
                  child: Text('Qty',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 11),
                      textAlign: TextAlign.center),
                ),
                Padding(
                  padding: EdgeInsets.all(6),
                  child: Text('Rate',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 11),
                      textAlign: TextAlign.right),
                ),
                Padding(
                  padding: EdgeInsets.all(6),
                  child: Text('Total',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 11),
                      textAlign: TextAlign.right),
                ),
              ],
            ),
            ...widget.sale.items.map((item) {
              return TableRow(
                decoration: BoxDecoration(
                  border:
                      Border(bottom: BorderSide(color: Colors.grey.shade200)),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(6),
                    child: Text('${item.name} (${item.sku})',
                        style:
                            const TextStyle(color: Colors.black, fontSize: 11)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(6),
                    child: Text('${item.quantity}',
                        style:
                            const TextStyle(color: Colors.black, fontSize: 11),
                        textAlign: TextAlign.center),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(6),
                    child: Text('\$${item.price.toStringAsFixed(2)}',
                        style:
                            const TextStyle(color: Colors.black, fontSize: 11),
                        textAlign: TextAlign.right),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(6),
                    child: Text(
                        '\$${(item.quantity * item.price).toStringAsFixed(2)}',
                        style:
                            const TextStyle(color: Colors.black, fontSize: 11),
                        textAlign: TextAlign.right),
                  ),
                ],
              );
            }).toList(),
          ],
        ),
        const SizedBox(height: 24),

        // Checkout Sums
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PAYMENT RECORDS',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          color: Colors.grey)),
                  const SizedBox(height: 8),
                  ...widget.sale.payments.map((p) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(p.method.toUpperCase(),
                            style: const TextStyle(
                                color: Colors.black54, fontSize: 11)),
                        Text('\$${p.amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                                color: Colors.black, fontSize: 11)),
                      ],
                    );
                  }).toList(),
                ],
              ),
            ),
            const SizedBox(width: 48),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Subtotal: \$${widget.sale.subtotal.toStringAsFixed(2)}',
                      style:
                          const TextStyle(color: Colors.black, fontSize: 12)),
                  if (widget.sale.discount > 0)
                    Text(
                        'Discount: -\$${widget.sale.discount.toStringAsFixed(2)}',
                        style:
                            const TextStyle(color: Colors.red, fontSize: 12)),
                  Text('Tax (GST): \$${widget.sale.tax.toStringAsFixed(2)}',
                      style:
                          const TextStyle(color: Colors.black, fontSize: 12)),
                  const Divider(height: 16),
                  Text(
                    'Grand Total: \$${widget.sale.total.toStringAsFixed(2)}',
                    style: TextStyle(
                        color: themeColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReceiptDashedDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final boxWidth = constraints.constrainWidth();
          const dashWidth = 4.0;
          final dashCount = (boxWidth / (2 * dashWidth)).floor();
          return Flex(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            direction: Axis.horizontal,
            children: List.generate(dashCount, (_) {
              return const SizedBox(
                width: dashWidth,
                height: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Colors.black45),
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Color get themeColor => const Color(0xFF9600FF);
}
