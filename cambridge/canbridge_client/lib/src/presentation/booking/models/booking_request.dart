import 'service_booking.dart';

class BookingRequest {
  final String userId;
  final String? orderId;
  final List<ServiceBooking> services;
  final double totalPrice;
  final DateTime createdAt;

  BookingRequest({
    required this.userId,
    this.orderId,
    required this.services,
    required this.totalPrice,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  double get calculatedTotalPrice =>
      services.fold(0, (sum, service) => sum + service.price);

  bool get isValid =>
      userId.isNotEmpty &&
      services.isNotEmpty &&
      services.every((s) => s.price >= 0);

  int get serviceCount => services.length;

  List<Map<String, dynamic>> get servicesJson =>
      services.map((s) => s.toJson()).toList();

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'order_id': orderId,
        'total_price': totalPrice,
        'created_at': createdAt.toIso8601String(),
        'services': servicesJson,
      };

  BookingRequest copyWith({
    String? userId,
    String? orderId,
    List<ServiceBooking>? services,
    double? totalPrice,
    DateTime? createdAt,
  }) =>
      BookingRequest(
        userId: userId ?? this.userId,
        orderId: orderId ?? this.orderId,
        services: services ?? this.services,
        totalPrice: totalPrice ?? this.totalPrice,
        createdAt: createdAt ?? this.createdAt,
      );
}

class BookingResponse {
  final bool success;
  final String? orderId;
  final String? message;
  final Map<String, dynamic>? data;

  BookingResponse({
    required this.success,
    this.orderId,
    this.message,
    this.data,
  });

  factory BookingResponse.fromJson(Map<String, dynamic> json) {
    return BookingResponse(
      success: json['success'] == true ||
          json['_statusCode'] == 200 ||
          json['_statusCode'] == 201,
      orderId: json['order_id']?.toString() ?? json['id']?.toString(),
      message: json['message'] as String?,
      data: json,
    );
  }

  factory BookingResponse.error(String message) {
    return BookingResponse(
      success: false,
      message: message,
    );
  }
}
