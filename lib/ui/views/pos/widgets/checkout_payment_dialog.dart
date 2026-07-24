import 'package:flutter/material.dart';
import 'package:saas_user/repositories/customer_repository.dart';

class CheckoutPaymentDialog extends StatefulWidget {
  final double totalAmount;
  final CustomerModel? selectedCustomer;
  final Function(List<Map<String, dynamic>> payments) onConfirm;

  const CheckoutPaymentDialog({
    Key? key,
    required this.totalAmount,
    this.selectedCustomer,
    required this.onConfirm,
  }) : super(key: key);

  @override
  State<CheckoutPaymentDialog> createState() => _CheckoutPaymentDialogState();
}

class _CheckoutPaymentDialogState extends State<CheckoutPaymentDialog> {
  final Map<String, bool> _activeMethods = {
    'cash': true,
    'card': false,
    'upi': false,
    'wallet': false,
    'cheque': false,
    'bank': false,
    'credit': false,
  };

  final Map<String, TextEditingController> _controllers = {};
  bool _loading = false;
  String? _errorMessage;

  final Map<String, String> _labels = {
    'cash': 'Cash',
    'card': 'Credit/Debit Card',
    'upi': 'UPI QR Scan',
    'wallet': 'Mobile Wallet',
    'cheque': 'Cheque payment',
    'bank': 'Direct Bank Wire',
    'credit': 'Store Credit (Debt)',
  };

  final Map<String, IconData> _icons = {
    'cash': Icons.payments_outlined,
    'card': Icons.credit_card,
    'upi': Icons.qr_code_scanner,
    'wallet': Icons.account_balance_wallet_outlined,
    'cheque': Icons.document_scanner_outlined,
    'bank': Icons.account_balance_outlined,
    'credit': Icons.assignment_ind_outlined,
  };

  @override
  void initState() {
    super.initState();
    // Initialize controllers with default zero values
    _activeMethods.forEach((method, isActive) {
      // Default cash to hold the total amount initially
      double initialVal = method == 'cash' ? widget.totalAmount : 0.0;
      _controllers[method] = TextEditingController(
          text: initialVal > 0 ? initialVal.toStringAsFixed(2) : '');
    });
  }

  @override
  void dispose() {
    _controllers.forEach((_, c) => c.dispose());
    super.dispose();
  }

  double get _totalEnteredPaid {
    double sum = 0.0;
    _activeMethods.forEach((method, isActive) {
      if (isActive) {
        sum += double.tryParse(_controllers[method]!.text) ?? 0.0;
      }
    });
    return sum;
  }

  double get _changeDue {
    final paid = _totalEnteredPaid;
    if (paid > widget.totalAmount) {
      return paid - widget.totalAmount;
    }
    return 0.0;
  }

  void _submit() async {
    setState(() {
      _errorMessage = null;
    });

    final paidSum = _totalEnteredPaid;
    final change = _changeDue;

    // Validate methods
    List<Map<String, dynamic>> payments = [];
    bool hasCredit = false;
    double creditAmount = 0.0;

    _activeMethods.forEach((method, isActive) {
      if (isActive) {
        final amt = double.tryParse(_controllers[method]!.text) ?? 0.0;
        if (amt > 0) {
          if (method == 'credit') {
            hasCredit = true;
            creditAmount = amt;
          }
          payments.add({
            'method': method,
            'amount': amt,
          });
        }
      }
    });

    if (payments.isEmpty) {
      setState(() {
        _errorMessage = 'Please specify at least one active payment amount.';
      });
      return;
    }

    if (hasCredit) {
      if (widget.selectedCustomer == null) {
        setState(() {
          _errorMessage =
              'Credit sales require selecting a registered customer profile.';
        });
        return;
      }

      // Perform local credit limit check
      final currentOutstanding = widget.selectedCustomer!.outstanding;
      final limit = widget.selectedCustomer!.creditLimit;
      if (limit > 0 && (currentOutstanding + creditAmount > limit)) {
        setState(() {
          _errorMessage =
              'Credit limit exceeded! Customer limit: \$${limit.toStringAsFixed(2)}. New outstanding balance would be \$${(currentOutstanding + creditAmount).toStringAsFixed(2)}.';
        });
        return;
      }
    }

    // Sum validation
    if (paidSum < widget.totalAmount) {
      setState(() {
        _errorMessage =
            'Insufficient amount entered. Paid: \$${paidSum.toStringAsFixed(2)} / Required: \$${widget.totalAmount.toStringAsFixed(2)}.';
      });
      return;
    }

    // If cash paid was high, deduct change due from cash payment entry
    if (change > 0) {
      // Find cash element and adjust it down so the database saves actual collected sum
      for (var i = 0; i < payments.length; i++) {
        if (payments[i]['method'] == 'cash') {
          payments[i]['amount'] = payments[i]['amount'] - change;
        }
      }
    }

    setState(() {
      _loading = true;
    });

    try {
      await widget.onConfirm(payments);
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      });
    }
  }

  // Helper to re-balance payments automatically if cash is clicked
  void _rebalancePayment() {
    setState(() {
      // Reset all text boxes to empty except active ones
      _activeMethods.forEach((method, isActive) {
        if (!isActive) {
          _controllers[method]!.text = '';
        }
      });

      // Calculate sum of other active modes
      double otherSum = 0.0;
      String? lastActiveMethod;
      int activeCount = 0;
      _activeMethods.forEach((method, isActive) {
        if (isActive) {
          activeCount++;
          lastActiveMethod = method;
        }
      });

      if (activeCount == 1 && lastActiveMethod != null) {
        // Just one mode handles everything
        _controllers[lastActiveMethod!]!.text =
            widget.totalAmount.toStringAsFixed(2);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCreditActive = _activeMethods['credit'] == true;

    return Dialog(
      backgroundColor: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Container(
        width: 620,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Invoice Checkout Payment',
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
                    style:
                        const TextStyle(color: Colors.redAccent, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Customer context banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.02),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF2C2F36)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.account_circle,
                            color: Colors.grey, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          widget.selectedCustomer != null
                              ? 'Customer: ${widget.selectedCustomer!.name} (${widget.selectedCustomer!.group.toUpperCase()})'
                              : 'Customer: Walk-in Client',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                        ),
                      ],
                    ),
                    if (widget.selectedCustomer != null)
                      Text(
                        'Debt: \$${widget.selectedCustomer!.outstanding.toStringAsFixed(2)} / Limit: \$${widget.selectedCustomer!.creditLimit.toStringAsFixed(2)}',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Payable Summary Big Display
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF131416),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF2C2F36)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('TOTAL PAYABLE AMOUNT',
                        style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: 11)),
                    Text('\$${widget.totalAmount.toStringAsFixed(2)}',
                        style: TextStyle(
                            color: theme.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 24)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'SELECT PAYMENT METHOD (SUPPORT SPLIT PAYMENT)',
                style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Split payments grid inputs
              Column(
                children: _controllers.keys.map((method) {
                  final isActive = _activeMethods[method] == true;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.white.withOpacity(0.01)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isActive
                            ? theme.primaryColor.withOpacity(0.3)
                            : const Color(0xFF2C2F36),
                      ),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          activeColor: theme.primaryColor,
                          value: isActive,
                          onChanged: (val) {
                            setState(() {
                              _activeMethods[method] = val ?? false;
                            });
                            _rebalancePayment();
                          },
                        ),
                        Icon(_icons[method],
                            color: isActive ? theme.primaryColor : Colors.grey,
                            size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: Text(
                            _labels[method]!,
                            style: TextStyle(
                              color: isActive ? Colors.white : Colors.grey,
                              fontWeight: isActive
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 3,
                          child: SizedBox(
                            height: 38,
                            child: TextFormField(
                              controller: _controllers[method],
                              enabled: isActive,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 13),
                              decoration: InputDecoration(
                                prefixText: '\$ ',
                                prefixStyle:
                                    const TextStyle(color: Colors.grey),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                hintText: '0.00',
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Colors.white.withOpacity(0.1)),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide:
                                      BorderSide(color: theme.primaryColor),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              onChanged: (val) {
                                setState(
                                    () {}); // Refresh calculated paid sum and change due
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const Divider(color: Color(0xFF2C2F36), height: 32),

              // Paid and Change Details
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('TOTAL ENTERED',
                          style: TextStyle(
                              color: Colors.grey,
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        '\$${_totalEnteredPaid.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: _totalEnteredPaid >= widget.totalAmount
                              ? Colors.greenAccent
                              : Colors.orangeAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('CHANGE DUE (CASH)',
                          style: TextStyle(
                              color: Colors.grey,
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        '\$${_changeDue.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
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
                        : const Text('Complete Checkout & Print'),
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
