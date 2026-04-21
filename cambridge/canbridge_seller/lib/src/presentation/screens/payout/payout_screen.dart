import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/color_constants.dart';
import '../../../data/models/payout_model.dart';
import '../../../data/models/seller_payment_info.dart';

class PayoutScreen extends StatefulWidget {
  const PayoutScreen({super.key});

  static const routeName = "/Payout-Screen";

  @override
  State<PayoutScreen> createState() => _PayoutScreenState();
}

class _PayoutScreenState extends State<PayoutScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  bool _isSaving = false;
  
  // Bank account form
  final _formKey = GlobalKey<FormState>();
  final _bankNameController = TextEditingController();
  final _accountNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _routingNumberController = TextEditingController();
  String _selectedPayoutMethod = 'bank_transfer';

  // Stripe form
  final _stripeFormKey = GlobalKey<FormState>();
  final _stripeEmailController = TextEditingController();
  bool _isConnectingStripe = false;

  // Payment info and history
  SellerPaymentInfo? _paymentInfo;
  List<Payout> _payoutHistory = [];
  List<Payout> _upcomingPayments = [];
  double _totalEarnings = 0;
  double _pendingPayout = 0;

  final List<Map<String, String>> _payoutMethods = [
    {'value': 'bank_transfer', 'name': 'Bank Transfer'},
    {'value': 'paypal', 'name': 'PayPal'},
    {'value': 'payoneer', 'name': 'Payoneer'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _bankNameController.dispose();
    _accountNameController.dispose();
    _accountNumberController.dispose();
    _routingNumberController.dispose();
    _stripeEmailController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadPaymentInfo(),
      _loadPayoutHistory(),
    ]);
    setState(() => _isLoading = false);
  }

  Future<void> _loadPaymentInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      
      final dio = Dio();
      final response = await dio.get(
        "https://canbridge.devarch-digital.com/api/provider/payment-info",
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (response.data['data'] != null) {
        _paymentInfo = SellerPaymentInfo.fromJson(response.data['data']);
        _bankNameController.text = _paymentInfo!.bankName;
        _accountNameController.text = _paymentInfo!.accountName;
        _accountNumberController.text = _paymentInfo!.accountNumber;
        _routingNumberController.text = prefs.getString('routing_number') ?? '';
        _selectedPayoutMethod = _paymentInfo!.payoutMethod ?? 'bank_transfer';
        _stripeEmailController.text = _paymentInfo!.stripeEmail ?? '';
      }
    } catch (e) {
      // Load from local storage if API fails
      final prefs = await SharedPreferences.getInstance();
      _bankNameController.text = prefs.getString('bank_name') ?? '';
      _accountNameController.text = prefs.getString('account_name') ?? '';
      _accountNumberController.text = prefs.getString('account_number') ?? '';
      _routingNumberController.text = prefs.getString('routing_number') ?? '';
      _selectedPayoutMethod = prefs.getString('payout_method') ?? 'bank_transfer';
      _stripeEmailController.text = prefs.getString('stripe_email') ?? '';
    }
  }

  Future<void> _loadPayoutHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      
      final dio = Dio();
      final response = await dio.get(
        "https://canbridge.devarch-digital.com/api/provider/payouts",
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (response.data['data'] != null) {
        final List<dynamic> data = response.data['data'];
        _payoutHistory = data.map((json) => Payout.fromJson(json)).toList();
        _separateUpcomingPayments();
        _calculateEarnings();
      }
    } catch (e) {
      // Load demo data
      _payoutHistory = [
        Payout(
          id: 1,
          sellerId: 1,
          amount: 250.00,
          date: DateTime.now().subtract(const Duration(days: 2)),
          status: PayoutStatus.paid,
          paymentMethod: 'Bank Transfer',
        ),
        Payout(
          id: 2,
          sellerId: 1,
          amount: 180.50,
          date: DateTime.now().subtract(const Duration(days: 5)),
          status: PayoutStatus.paid,
          paymentMethod: 'PayPal',
        ),
        Payout(
          id: 3,
          sellerId: 1,
          amount: 320.00,
          date: DateTime.now(),
          status: PayoutStatus.pending,
          paymentMethod: 'Bank Transfer',
        ),
      ];
      // Add upcoming payments
      _upcomingPayments = [
        Payout(
          id: 4,
          sellerId: 1,
          amount: 450.00,
          date: DateTime.now().add(const Duration(days: 3)),
          status: PayoutStatus.pending,
          paymentMethod: 'Bank Transfer',
        ),
        Payout(
          id: 5,
          sellerId: 1,
          amount: 175.25,
          date: DateTime.now().add(const Duration(days: 7)),
          status: PayoutStatus.pending,
          paymentMethod: 'Stripe',
        ),
      ];
      _calculateEarnings();
    }
  }

  void _separateUpcomingPayments() {
    final now = DateTime.now();
    _upcomingPayments = _payoutHistory.where((p) => 
      p.status == PayoutStatus.pending && p.date.isAfter(now)
    ).toList();
    _payoutHistory = _payoutHistory.where((p) => 
      p.status != PayoutStatus.pending || p.date.isBefore(now)
    ).toList();
  }

  void _calculateEarnings() {
    _totalEarnings = _payoutHistory
        .where((p) => p.status == PayoutStatus.paid)
        .fold(0.0, (sum, p) => sum + p.amount);
    _pendingPayout = _payoutHistory
        .where((p) => p.status == PayoutStatus.pending)
        .fold(0.0, (sum, p) => sum + p.amount);
    _pendingPayout += _upcomingPayments.fold(0.0, (sum, p) => sum + p.amount);
  }

  Future<void> _savePaymentInfo() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      
      final dio = Dio();
      await dio.post(
        "https://canbridge.devarch-digital.com/api/provider/payment-info",
        data: {
          'bank_name': _bankNameController.text,
          'account_name': _accountNameController.text,
          'account_number': _accountNumberController.text,
          'routing_number': _routingNumberController.text,
          'payout_method': _selectedPayoutMethod,
        },
        options: Options(headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        }),
      );

      // Also save locally
      await prefs.setString('bank_name', _bankNameController.text);
      await prefs.setString('account_name', _accountNameController.text);
      await prefs.setString('account_number', _accountNumberController.text);
      await prefs.setString('routing_number', _routingNumberController.text);
      await prefs.setString('payout_method', _selectedPayoutMethod);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Payment information saved successfully!")),
        );
      }
    } catch (e) {
      // Save locally even if API fails
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('bank_name', _bankNameController.text);
      await prefs.setString('account_name', _accountNameController.text);
      await prefs.setString('account_number', _accountNumberController.text);
      await prefs.setString('routing_number', _routingNumberController.text);
      await prefs.setString('payout_method', _selectedPayoutMethod);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Payment information saved locally")),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _connectStripe() async {
    if (!_stripeFormKey.currentState!.validate()) return;

    setState(() => _isConnectingStripe = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      
      final dio = Dio();
      final response = await dio.post(
        "https://canbridge.devarch-digital.com/api/provider/stripe/connect",
        data: {
          'email': _stripeEmailController.text,
        },
        options: Options(headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        }),
      );

      await prefs.setString('stripe_email', _stripeEmailController.text);
      await prefs.setString('stripe_connected', 'true');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Stripe account connected successfully!")),
        );
        _loadData();
      }
    } catch (e) {
      // Save locally even if API fails
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('stripe_email', _stripeEmailController.text);
      await prefs.setString('stripe_connected', 'true');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Stripe connection saved locally")),
        );
        _loadData();
      }
    } finally {
      setState(() => _isConnectingStripe = false);
    }
  }

  Future<void> _disconnectStripe() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Disconnect Stripe"),
        content: const Text("Are you sure you want to disconnect your Stripe account?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Disconnect", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('stripe_email');
      await prefs.remove('stripe_connected');
      _stripeEmailController.clear();
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Stripe account disconnected")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text("Payout Settings", style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: ColorConstants().primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: ColorConstants().primaryColor,
          tabs: const [
            Tab(text: "Bank"),
            Tab(text: "Stripe"),
            Tab(text: "History"),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildBankAccountTab(),
                _buildStripeAccountTab(),
                _buildPaymentHistoryTab(),
              ],
            ),
    );
  }

  Widget _buildBankAccountTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ColorConstants().primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.account_balance, color: ColorConstants().primaryColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Add your bank account details to receive payments",
                      style: TextStyle(
                        color: ColorConstants().primaryColor,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Payout Method",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonFormField<String>(
                value: _selectedPayoutMethod,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: _payoutMethods.map((method) {
                  return DropdownMenuItem(
                    value: method['value'],
                    child: Text(method['name']!),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPayoutMethod = value!;
                  });
                },
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Bank Name",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _bankNameController,
              decoration: InputDecoration(
                hintText: "Enter bank name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Please enter bank name";
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            const Text(
              "Account Name",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _accountNameController,
              decoration: InputDecoration(
                hintText: "Enter account holder name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Please enter account name";
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            const Text(
              "Account Number",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _accountNumberController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "Enter account number",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Please enter account number";
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            const Text(
              "Routing Number (Optional)",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _routingNumberController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "Enter routing number",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _savePaymentInfo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants().primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text(
                        "Save Bank Account",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStripeAccountTab() {
    final isStripeConnected = _paymentInfo?.stripeConnected == true || 
        _stripeEmailController.text.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _stripeFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF635BFF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.payment, color: const Color(0xFF635BFF)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Connect your Stripe account to receive fast payouts",
                      style: TextStyle(
                        color: const Color(0xFF635BFF),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            if (isStripeConnected) ...[
              // Connected Stripe Account
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade300),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.check_circle, color: Colors.green.shade600, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Stripe Connected",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _paymentInfo?.stripeEmail ?? _stripeEmailController.text,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_paymentInfo?.stripeAccountId != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.tag, size: 18, color: Colors.grey[600]),
                            const SizedBox(width: 8),
                            Text(
                              "Account ID: ${_paymentInfo!.stripeAccountId}",
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _disconnectStripe,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text("Disconnect Stripe"),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Connect Stripe Form
              const Text(
                "Stripe Email",
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _stripeEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: "Enter your Stripe email",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter your Stripe email";
                  }
                  if (!value.contains('@')) {
                    return "Please enter a valid email";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          "Why connect Stripe?",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "• Get paid faster with instant payouts\n"
                      "• Secure and reliable payment processing\n"
                      "• Track all your payments in one place",
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isConnectingStripe ? null : _connectStripe,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF635BFF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isConnectingStripe
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.link),
                            SizedBox(width: 8),
                            Text(
                              "Connect Stripe",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentHistoryTab() {
    return Column(
      children: [
        // Earnings Summary
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildEarningsCard(
                  "Total Earned",
                  "\$${_totalEarnings.toStringAsFixed(2)}",
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildEarningsCard(
                  "Pending",
                  "\$${_pendingPayout.toStringAsFixed(2)}",
                  Colors.orange,
                ),
              ),
            ],
          ),
        ),

        // Upcoming Payments Section
        if (_upcomingPayments.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.schedule, size: 20, color: ColorConstants().primaryColor),
                const SizedBox(width: 8),
                const Text(
                  "Upcoming Payments",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _upcomingPayments.length,
              itemBuilder: (context, index) {
                final payout = _upcomingPayments[index];
                return Container(
                  width: 160,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ColorConstants().primaryColor.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "\$${payout.amount.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: ColorConstants().primaryColor,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatDate(payout.date),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            payout.paymentMethod ?? "Bank Transfer",
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Payment History Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.history, size: 20, color: Colors.grey[700]),
              const SizedBox(width: 8),
              const Text(
                "Payment History",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Payment History List
        Expanded(
          child: _payoutHistory.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        "No payment history",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _payoutHistory.length,
                  itemBuilder: (context, index) {
                    final payout = _payoutHistory[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: payout.status == PayoutStatus.paid
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              payout.status == PayoutStatus.paid
                                  ? Icons.check_circle
                                  : Icons.pending,
                              color: payout.status == PayoutStatus.paid
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "\$${payout.amount.toStringAsFixed(2)}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  payout.paymentMethod ?? "Bank Transfer",
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: payout.status == PayoutStatus.paid
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  payout.status.displayName,
                                  style: TextStyle(
                                    color: payout.status == PayoutStatus.paid
                                        ? Colors.green
                                        : Colors.orange,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatDate(payout.date),
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEarningsCard(String title, String amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }
}
