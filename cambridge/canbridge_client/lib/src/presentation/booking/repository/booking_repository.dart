import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/booking_request.dart';
import '../models/service_booking.dart';

class BookingRepository {
  static const String _baseUrl = 'https://canbridge.devarch-digital.com/api';
  final Dio _dio;

  BookingRepository({Dio? dio}) : _dio = dio ?? Dio();

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('tokenClient');
  }

  Future<BookingResponse> submitBooking({
    required int orderId,
    required List<ServiceBooking> services,
  }) async {
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        return BookingResponse.error('Authentication required. Please login again.');
      }

      final servicesData = services.map((s) => s.toJson()).toList();

      final formData = FormData.fromMap({
        'services': servicesData,
        'terms_and_conditions': [{}],
      });

      final response = await _dio.post(
        '$_baseUrl/customer/order/book/$orderId',
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return BookingResponse(
          success: true,
          orderId: orderId.toString(),
          message: 'Order booked successfully!',
          data: response.data,
        );
      }

      return BookingResponse.error(
        response.data?['message'] ?? 'Failed to submit booking',
      );
    } on DioException catch (e) {
      String errorMessage = 'Network error. Please try again.';
      
      if (e.response?.data != null) {
        if (e.response?.data is Map) {
          errorMessage = e.response?.data['message'] ?? 
                        e.response?.data['error'] ?? 
                        errorMessage;
        } else {
          errorMessage = e.response?.data?.toString() ?? errorMessage;
        }
      }
      
      return BookingResponse.error(errorMessage);
    } catch (e) {
      return BookingResponse.error('An unexpected error occurred: $e');
    }
  }

  Future<BookingResponse> submitBookingWithFiles({
    required int orderId,
    required List<ServiceBooking> services,
    required Map<String, List<File>> serviceFiles,
  }) async {
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        return BookingResponse.error('Authentication required. Please login again.');
      }

      final servicesData = services.map((s) => s.toJson()).toList();
      final formData = FormData.fromMap({
        'services': servicesData,
        'terms_and_conditions': [{}],
      });

      for (final entry in serviceFiles.entries) {
        for (final file in entry.value) {
          formData.files.add(MapEntry(
            '${entry.key}[]',
            await MultipartFile.fromFile(
              file.path,
              filename: file.path.split('/').last,
            ),
          ));
        }
      }

      final response = await _dio.post(
        '$_baseUrl/customer/order/book/$orderId',
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return BookingResponse(
          success: true,
          orderId: orderId.toString(),
          message: 'Order booked successfully!',
          data: response.data,
        );
      }

      return BookingResponse.error(
        response.data?['message'] ?? 'Failed to submit booking',
      );
    } on DioException catch (e) {
      return BookingResponse.error(
        e.response?.data?['message'] ?? 
        e.response?.data?.toString() ?? 
        'Network error. Please try again.',
      );
    } catch (e) {
      return BookingResponse.error('An unexpected error occurred: $e');
    }
  }

  Future<BookingResponse> processPayment({
    required int orderId,
    required String paymentMethodId,
  }) async {
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        return BookingResponse.error('Authentication required. Please login again.');
      }

      final response = await _dio.post(
        '$_baseUrl/customer/order/$orderId/pay/all',
        data: {'payment_method_id': paymentMethodId},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return BookingResponse(
          success: true,
          orderId: orderId.toString(),
          message: 'Payment successful!',
          data: response.data,
        );
      }

      return BookingResponse.error(
        response.data?['message'] ?? 'Payment failed',
      );
    } on DioException catch (e) {
      return BookingResponse.error(
        e.response?.data?['message'] ?? 'Payment failed. Please try again.',
      );
    } catch (e) {
      return BookingResponse.error('An unexpected error occurred: $e');
    }
  }
}
