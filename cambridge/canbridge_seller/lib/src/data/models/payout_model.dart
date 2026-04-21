enum PayoutStatus {
  pending,
  paid,
  failed,
  cancelled;

  String get displayName {
    switch (this) {
      case PayoutStatus.pending:
        return 'Pending';
      case PayoutStatus.paid:
        return 'Paid';
      case PayoutStatus.failed:
        return 'Failed';
      case PayoutStatus.cancelled:
        return 'Cancelled';
    }
  }

  static PayoutStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'pending':
        return PayoutStatus.pending;
      case 'paid':
      case 'completed':
        return PayoutStatus.paid;
      case 'failed':
        return PayoutStatus.failed;
      case 'cancelled':
        return PayoutStatus.cancelled;
      default:
        return PayoutStatus.pending;
    }
  }
}

class Payout {
  final int? id;
  final int sellerId;
  final double amount;
  final DateTime date;
  final PayoutStatus status;
  final String? paymentMethod;
  final String? transactionId;
  final String? notes;

  Payout({
    this.id,
    required this.sellerId,
    required this.amount,
    required this.date,
    required this.status,
    this.paymentMethod,
    this.transactionId,
    this.notes,
  });

  factory Payout.fromJson(Map<String, dynamic> json) {
    return Payout(
      id: json['id'],
      sellerId: json['seller_id'] ?? 0,
      amount: (json['amount'] is num) 
          ? (json['amount'] as num).toDouble() 
          : double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      date: json['date'] != null 
          ? DateTime.tryParse(json['date']) ?? DateTime.now()
          : DateTime.now(),
      status: PayoutStatus.fromString(json['status']),
      paymentMethod: json['payment_method'],
      transactionId: json['transaction_id'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seller_id': sellerId,
      'amount': amount,
      'date': date.toIso8601String(),
      'status': status.name,
      'payment_method': paymentMethod,
      'transaction_id': transactionId,
      'notes': notes,
    };
  }

  Payout copyWith({
    int? id,
    int? sellerId,
    double? amount,
    DateTime? date,
    PayoutStatus? status,
    String? paymentMethod,
    String? transactionId,
    String? notes,
  }) {
    return Payout(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      transactionId: transactionId ?? this.transactionId,
      notes: notes ?? this.notes,
    );
  }
}

class SellerEarnings {
  final double totalEarnings;
  final double pendingPayout;
  final double completedPayout;
  final List<Payout> recentPayouts;

  SellerEarnings({
    required this.totalEarnings,
    required this.pendingPayout,
    required this.completedPayout,
    required this.recentPayouts,
  });

  factory SellerEarnings.fromJson(Map<String, dynamic> json) {
    return SellerEarnings(
      totalEarnings: (json['total_earnings'] is num) 
          ? (json['total_earnings'] as num).toDouble() 
          : double.tryParse(json['total_earnings']?.toString() ?? '0') ?? 0.0,
      pendingPayout: (json['pending_payout'] is num) 
          ? (json['pending_payout'] as num).toDouble() 
          : double.tryParse(json['pending_payout']?.toString() ?? '0') ?? 0.0,
      completedPayout: (json['completed_payout'] is num) 
          ? (json['completed_payout'] as num).toDouble() 
          : double.tryParse(json['completed_payout']?.toString() ?? '0') ?? 0.0,
      recentPayouts: json['recent_payouts'] != null
          ? (json['recent_payouts'] as List)
              .map((p) => Payout.fromJson(p))
              .toList()
          : [],
    );
  }
}
