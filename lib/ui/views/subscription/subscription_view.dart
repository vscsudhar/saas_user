import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'subscription_viewmodel.dart';
import 'package:saas_user/repositories/company_repository.dart';

class SubscriptionView extends StackedView<SubscriptionViewModel> {
  const SubscriptionView({Key? key}) : super(key: key);
  @override
  Widget builder(
    BuildContext context,
    SubscriptionViewModel viewModel,
    Widget? child,
  ) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 900;

    if (viewModel.isBusy) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF9600FF),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Subscription Plans',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Currently active plan for ${viewModel.companyName}: ${viewModel.currentPlan.toUpperCase()}',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          if (viewModel.errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Text(
                viewModel.errorMessage!,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: isWide ? Axis.horizontal : Axis.vertical,
              child: isWide
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _buildPlansList(context, viewModel, true),
                      ),
                    )
                  : Column(
                      children: _buildPlansList(context, viewModel, false),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPlansList(
      BuildContext context, SubscriptionViewModel viewModel, bool isWide) {
    final list = <Widget>[];
    final plans = viewModel.plans;
    final currencySymbol = viewModel.companyCurrency == 'INR' ? '₹' : '\$';

    String formatLimit(int limit, {String suffix = ''}) {
      if (limit >= 999) {
        return 'Unlimited$suffix';
      }
      return '$limit$suffix';
    }

    String formatStorage(int bytes) {
      if (bytes >= 1024 * 1024 * 1024) {
        return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(0)}GB';
      } else if (bytes >= 1024 * 1024) {
        return '${(bytes / (1024 * 1024)).toStringAsFixed(0)}MB';
      }
      return '$bytes Bytes';
    }

    for (int i = 0; i < plans.length; i++) {
      final plan = plans[i];
      final List<String> features = [];
      String limitDesc = '';
      
      if (plan.code == 'FREE') {
        features.addAll([
          'Basic inventory control',
          '${formatLimit(plan.userLimit, suffix: " user")}, ${formatLimit(plan.deviceLimit, suffix: " terminal")} pairing',
          'Limit: ${formatLimit(plan.productLimit)} products max',
          'Standard reporting'
        ]);
        limitDesc = 'Up to ${formatLimit(plan.productLimit)} products';
      } else if (plan.code == 'STARTER') {
        features.addAll([
          'Basic inventory & sales tools',
          '${formatLimit(plan.userLimit, suffix: " user")}, ${formatLimit(plan.deviceLimit, suffix: " terminal")} pairing',
          'Limit: ${formatLimit(plan.productLimit)} products max',
          '${formatStorage(plan.storageLimit)} cloud storage quota'
        ]);
        limitDesc = 'Up to ${formatLimit(plan.productLimit)} products';
      } else if (plan.code == 'BASIC') {
        features.addAll([
          'Everything in Starter',
          'Up to ${formatLimit(plan.userLimit, suffix: " users")} & ${formatLimit(plan.deviceLimit, suffix: " terminals")}',
          'Limit: ${formatLimit(plan.productLimit)} products capacity',
          '${formatStorage(plan.storageLimit)} high-speed cloud storage',
          'Priority email support'
        ]);
        limitDesc = 'Up to ${formatLimit(plan.userLimit, suffix: " users")} & ${formatLimit(plan.productLimit)} products';
      } else if (plan.code == 'PROFESSIONAL') {
        features.addAll([
          'Everything in Basic',
          'Up to ${formatLimit(plan.userLimit, suffix: " users")} & ${formatLimit(plan.deviceLimit, suffix: " terminals")}',
          'Limit: ${formatLimit(plan.productLimit)} products capacity',
          '${formatStorage(plan.storageLimit)} premium cloud storage',
          'Rack zones organization support',
          'Extended reports & data export'
        ]);
        limitDesc = 'Up to ${formatLimit(plan.userLimit, suffix: " users")} & ${formatLimit(plan.productLimit)} products';
      } else {
        features.addAll([
          'Everything in Professional',
          '${formatLimit(plan.userLimit, suffix: " users")} & ${formatLimit(plan.deviceLimit, suffix: " terminals")}',
          '${formatLimit(plan.productLimit, suffix: " products")} & ${formatLimit(plan.customerLimit, suffix: " customers")}',
          '${formatStorage(plan.storageLimit)} cloud backup quota',
          'Dedicated 24/7 support line'
        ]);
        limitDesc = 'Unlimited resources';
      }

      list.add(
        _buildPlanCard(
          context: context,
          viewModel: viewModel,
          title: '${plan.name} Plan',
          price: '$currencySymbol${plan.monthlyPrice.toStringAsFixed(2)}',
          period: plan.code == 'FREE' ? 'forever' : 'monthly',
          limitDesc: limitDesc,
          features: features,
          planType: plan.code.toLowerCase(),
          color: plan.code == 'BASIC' ? const Color(0xFF2C2F36) : const Color(0xFF1E2024),
          isRecommended: plan.code == 'BASIC',
          isWide: isWide,
        ),
      );

      if (i < plans.length - 1) {
        list.add(const SizedBox(width: 24, height: 24));
      }
    }

    return list;
  }

  Widget _buildPlanCard({
    required BuildContext context,
    required SubscriptionViewModel viewModel,
    required String title,
    required String price,
    required String period,
    required String limitDesc,
    required List<String> features,
    required String planType,
    required Color color,
    bool isRecommended = false,
    required bool isWide,
  }) {
    final theme = Theme.of(context);
    final isActive = viewModel.currentPlan == planType;

    final cardContent = Container(
      width: isWide ? 300 : double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive
              ? const Color(0xFF9600FF)
              : (isRecommended
                  ? const Color(0xFF9600FF).withOpacity(0.5)
                  : const Color(0xFF2C2F36)),
          width: isActive ? 2 : 1,
        ),
        boxShadow: isRecommended
            ? [
                BoxShadow(
                  color: const Color(0xFF9600FF).withOpacity(0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                )
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isRecommended) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF9600FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'RECOMMENDED',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                price,
                style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const SizedBox(width: 4),
              Text(
                '/$period',
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            limitDesc,
            style: const TextStyle(color: Colors.purpleAccent, fontSize: 12),
          ),
          const SizedBox(height: 24),
          const Divider(color: Color(0xFF2C2F36), height: 1),
          const SizedBox(height: 24),
          const Text(
            'FEATURES INCLUDED:',
            style: TextStyle(
                color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...features.map((f) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  children: [
                    const Icon(Icons.check, color: Color(0xFF9600FF), size: 16),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        f,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              )),
          if (isWide) ...[
            const Spacer(),
            const SizedBox(height: 24),
          ] else ...[
            const SizedBox(height: 24),
          ],
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isActive
                    ? Colors.transparent
                    : (isRecommended
                        ? const Color(0xFF9600FF)
                        : Colors.white10),
                foregroundColor: isActive ? Colors.grey : Colors.white,
                side: isActive ? const BorderSide(color: Colors.grey) : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: isActive
                  ? null
                  : () => _openCheckoutDialog(
                      context, viewModel, planType, title, price),
              child: Text(
                isActive ? 'Active Plan' : 'Select Plan',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );

    return cardContent;
  }

  void _openCheckoutDialog(
    BuildContext context,
    SubscriptionViewModel viewModel,
    String planType,
    String planName,
    String planPrice,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => _CheckoutPaymentDialog(
        planType: planType,
        planName: planName,
        planPrice: planPrice,
        onPaymentSuccess: () async {
          // Trigger the plan upgrade call
          final success = await viewModel.processUpgrade(planType);
          if (success) {
            Navigator.pop(dialogCtx); // close checkout dialog
            _showSuccessDialog(context, planName);
          }
        },
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, String planName) {
    showDialog(
      context: context,
      builder: (successCtx) => AlertDialog(
        backgroundColor: const Color(0xFF1E2024),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF2C2F36)),
        ),
        title: const Center(
          child:
              Icon(Icons.check_circle_outline, size: 72, color: Colors.green),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'PAYMENT SUCCESSFUL!',
              style: TextStyle(
                  color: Colors.green,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Your company has successfully upgraded to the $planName.',
              style: const TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(successCtx),
              child: const Text('GET STARTED'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  SubscriptionViewModel viewModelBuilder(BuildContext context) =>
      SubscriptionViewModel()..init();
}

class _CheckoutPaymentDialog extends StatefulWidget {
  final String planType;
  final String planName;
  final String planPrice;
  final VoidCallback onPaymentSuccess;

  const _CheckoutPaymentDialog({
    Key? key,
    required this.planType,
    required this.planName,
    required this.planPrice,
    required this.onPaymentSuccess,
  }) : super(key: key);

  @override
  State<_CheckoutPaymentDialog> createState() => _CheckoutPaymentDialogState();
}

class _CheckoutPaymentDialogState extends State<_CheckoutPaymentDialog> {
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _nameController = TextEditingController();

  bool _loading = false;
  String? _error;

  void _submit() async {
    setState(() {
      _error = null;
    });

    if (widget.planType != 'free') {
      if (_cardNumberController.text.trim().isEmpty ||
          _expiryController.text.trim().isEmpty ||
          _cvvController.text.trim().isEmpty ||
          _nameController.text.trim().isEmpty) {
        setState(() {
          _error = 'Please fill in all credit card payment fields.';
        });
        return;
      }
    }

    setState(() {
      _loading = true;
    });

    // Simulate mock gateway charge delay
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _loading = false;
    });

    widget.onPaymentSuccess();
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
        width: 450,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.planType == 'free'
                        ? 'Confirm Plan Selection'
                        : 'Upgrade Subscription Checkout',
                    style: const TextStyle(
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
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Text(
                    _error!,
                    style:
                        const TextStyle(color: Colors.redAccent, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF131416),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.planName,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      widget.planPrice,
                      style: TextStyle(
                          color: theme.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (widget.planType != 'free') ...[
                const SizedBox(height: 24),
                const Text(
                  'CREDIT CARD DETAILS',
                  style: TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _cardNumberController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Card Number',
                    hintText: '4111 2222 3333 4444',
                    prefixIcon: Icon(Icons.credit_card),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _expiryController,
                        decoration: const InputDecoration(
                          labelText: 'Expiry Date',
                          hintText: 'MM/YY',
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: _cvvController,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'CVV',
                          hintText: '123',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Cardholder Name',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 32),
                const Center(
                  child: Text(
                    'No payment details are required for the Free Tier.',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ),
              ],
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
                        : Text(widget.planType == 'free'
                            ? 'Confirm'
                            : 'Pay & Upgrade'),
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
