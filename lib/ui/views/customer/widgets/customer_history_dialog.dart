import 'package:flutter/material.dart';
import 'package:saas_user/repositories/customer_repository.dart';

class CustomerHistoryDialog extends StatelessWidget {
  final CustomerModel customer;

  const CustomerHistoryDialog({
    Key? key,
    required this.customer,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isVIP = customer.group == 'vip';
    final isWholesale = customer.group == 'wholesale';

    return Dialog(
      backgroundColor: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Container(
        width: 440,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Customer Profile & Summary',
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

            // Profile info card
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.primaryColor.withOpacity(0.15),
                  child:
                      Icon(Icons.person, color: theme.primaryColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isVIP
                              ? Colors.amber.withOpacity(0.15)
                              : isWholesale
                                  ? Colors.tealAccent.withOpacity(0.15)
                                  : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: isVIP
                                ? Colors.amber.withOpacity(0.3)
                                : isWholesale
                                    ? Colors.tealAccent.withOpacity(0.3)
                                    : Colors.white.withOpacity(0.1),
                          ),
                        ),
                        child: Text(
                          customer.group.toUpperCase(),
                          style: TextStyle(
                            color: isVIP
                                ? Colors.amber
                                : isWholesale
                                    ? Colors.tealAccent
                                    : Colors.grey,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Metrics Grid
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'OUTSTANDING CREDIT',
                    '\$${customer.outstanding.toStringAsFixed(2)}',
                    customer.outstanding > 0
                        ? Colors.redAccent
                        : Colors.greenAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    'CREDIT LIMIT',
                    '\$${customer.creditLimit.toStringAsFixed(2)}',
                    Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'TOTAL VISITS/PURCHASES',
                    '${customer.purchaseCount} orders',
                    Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    'LIFETIME REVENUE',
                    '\$${customer.totalPurchaseAmount.toStringAsFixed(2)}',
                    theme.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Contact & Notes Details
            const Text(
              'CONTACT INFORMATION',
              style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildContactRow(Icons.phone, customer.phone),
            if (customer.email.isNotEmpty) ...[
              const SizedBox(height: 6),
              _buildContactRow(Icons.email_outlined, customer.email),
            ],
            const Divider(color: Color(0xFF2C2F36), height: 24),

            const Text(
              'CLIENT NOTES',
              style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.02),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2C2F36)),
              ),
              child: Text(
                customer.notes.isNotEmpty
                    ? customer.notes
                    : 'No notes registered for this customer.',
                style: TextStyle(
                  color:
                      customer.notes.isNotEmpty ? Colors.white70 : Colors.grey,
                  fontSize: 13,
                  fontStyle: customer.notes.isNotEmpty
                      ? FontStyle.normal
                      : FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to CRM'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String val, Color valColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF131416),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2C2F36)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
                fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            val,
            style: TextStyle(
                fontSize: 18, color: valColor, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String detail) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Text(
          detail,
          style: const TextStyle(color: Colors.white, fontSize: 13),
        ),
      ],
    );
  }
}
