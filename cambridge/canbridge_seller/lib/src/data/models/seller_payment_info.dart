class SellerPaymentInfo {
  final int? id;
  final String bankName;
  final String accountName;
  final String accountNumber;
  final String? payoutMethod;
  final int? sellerId;
  
  // Stripe fields
  final String? stripeAccountId;
  final String? stripeEmail;
  final bool? stripeConnected;

  SellerPaymentInfo({
    this.id,
    required this.bankName,
    required this.accountName,
    required this.accountNumber,
    this.payoutMethod,
    this.sellerId,
    this.stripeAccountId,
    this.stripeEmail,
    this.stripeConnected,
  });

  factory SellerPaymentInfo.fromJson(Map<String, dynamic> json) {
    return SellerPaymentInfo(
      id: json['id'],
      bankName: json['bank_name'] ?? '',
      accountName: json['account_name'] ?? '',
      accountNumber: json['account_number'] ?? '',
      payoutMethod: json['payout_method'],
      sellerId: json['seller_id'],
      stripeAccountId: json['stripe_account_id'],
      stripeEmail: json['stripe_email'],
      stripeConnected: json['stripe_connected'] == true || json['stripe_connected'] == 'true',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bank_name': bankName,
      'account_name': accountName,
      'account_number': accountNumber,
      'payout_method': payoutMethod,
      'seller_id': sellerId,
      'stripe_account_id': stripeAccountId,
      'stripe_email': stripeEmail,
      'stripe_connected': stripeConnected,
    };
  }

  SellerPaymentInfo copyWith({
    int? id,
    String? bankName,
    String? accountName,
    String? accountNumber,
    String? payoutMethod,
    int? sellerId,
    String? stripeAccountId,
    String? stripeEmail,
    bool? stripeConnected,
  }) {
    return SellerPaymentInfo(
      id: id ?? this.id,
      bankName: bankName ?? this.bankName,
      accountName: accountName ?? this.accountName,
      accountNumber: accountNumber ?? this.accountNumber,
      payoutMethod: payoutMethod ?? this.payoutMethod,
      sellerId: sellerId ?? this.sellerId,
      stripeAccountId: stripeAccountId ?? this.stripeAccountId,
      stripeEmail: stripeEmail ?? this.stripeEmail,
      stripeConnected: stripeConnected ?? this.stripeConnected,
    );
  }
}

enum PayoutMethod {
  bankTransfer,
  paypal,
  payoneer,
  other;

  String get displayName {
    switch (this) {
      case PayoutMethod.bankTransfer:
        return 'Bank Transfer';
      case PayoutMethod.paypal:
        return 'PayPal';
      case PayoutMethod.payoneer:
        return 'Payoneer';
      case PayoutMethod.other:
        return 'Other';
    }
  }

  static PayoutMethod fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'bank_transfer':
      case 'bank':
        return PayoutMethod.bankTransfer;
      case 'paypal':
        return PayoutMethod.paypal;
      case 'payoneer':
        return PayoutMethod.payoneer;
      default:
        return PayoutMethod.other;
    }
  }
}
