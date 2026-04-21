import 'dart:convert';
import 'dart:developer';

import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/data/storage/storage_keys.dart';
import 'package:canbridge_clean/src/dependency_injection/di_repo.dart';
import 'package:canbridge_clean/src/presentation/bookings/AirpportView.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canbridge_clean/src/presentation/bookings/detailsorder.dart';
import 'dart:io';
import 'package:dio/dio.dart';

void printServerError(String context, dynamic error, {Map<String, dynamic>? response}) {
  print('===========================================');
  print('💥 SERVER ERROR - $context');
  print('===========================================');
  print('Error: $error');
  if (response != null) {
    print('Response: ${json.encode(response)}');
  }
  print('===========================================');
}

Future<String?> getStripeSecret() async {
  try {
    if (!dotenv.isInitialized) {
      print("Initializing dotenv for Stripe from assets...");
      await dotenv.load(fileName: 'assets/.env');
    }
    final secret = dotenv.env['STRIPE_SECRET'];
    if (secret == null || secret.isEmpty) {
      print('===========================================');
      print('💥 STRIPE_SECRET not found!');
      print('===========================================');
      print('Please create assets/.env file with:');
      print('STRIPE_SECRET=your_stripe_secret_key');
      print('===========================================');
      return null;
    }
    print("Stripe secret loaded successfully");
    return secret;
  } catch (e) {
    print('===========================================');
    print('💥 Failed to load .env file from assets');
    print('===========================================');
    print('Error: $e');
    print('Please ensure you have assets/.env file');
    print('===========================================');
    return null;
  }
}

const int kMaxPaymentRetries = 3;
const Duration kRetryDelay = Duration(milliseconds: 1500);

class PaymentRetryState {
  final bool isRetrying;
  final int attemptNumber;
  final String? message;
  final bool isPaymentSuccess;
  final String? errorMessage;

  const PaymentRetryState({
    this.isRetrying = false,
    this.attemptNumber = 0,
    this.message,
    this.isPaymentSuccess = false,
    this.errorMessage,
  });

  PaymentRetryState copyWith({
    bool? isRetrying,
    int? attemptNumber,
    String? message,
    bool? isPaymentSuccess,
    String? errorMessage,
  }) {
    return PaymentRetryState(
      isRetrying: isRetrying ?? this.isRetrying,
      attemptNumber: attemptNumber ?? this.attemptNumber,
      message: message ?? this.message,
      isPaymentSuccess: isPaymentSuccess ?? this.isPaymentSuccess,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

typedef RetryStateCallback = void Function(PaymentRetryState state);

Future<bool> processPaymentWithRetry({
  required Future<bool> Function() paymentFunction,
  required RetryStateCallback onStateChange,
  int maxRetries = kMaxPaymentRetries,
  Duration retryDelay = kRetryDelay,
  required bool Function() isCancelled,
}) async {
  int attempt = 0;
  bool paymentSuccess = false;

  while (attempt < maxRetries) {
    if (isCancelled()) {
      return false;
    }

    attempt++;

    onStateChange(PaymentRetryState(
      isRetrying: true,
      attemptNumber: attempt,
      message: 'Processing payment (Attempt $attempt of $maxRetries)',
    ));

    try {
      paymentSuccess = await paymentFunction();

      if (paymentSuccess) {
        onStateChange(PaymentRetryState(
          isRetrying: false,
          attemptNumber: attempt,
          isPaymentSuccess: true,
          message: 'Payment successful!',
        ));
        return true;
      }
    } catch (e) {
      print('Payment attempt $attempt failed: $e');

      if (attempt >= maxRetries) {
        onStateChange(PaymentRetryState(
          isRetrying: false,
          attemptNumber: attempt,
          errorMessage: 'We couldn\'t complete your payment after several attempts. Please try again or use another payment method.',
        ));
        return false;
      }
    }

    if (attempt < maxRetries) {
      if (isCancelled()) {
        return false;
      }

      onStateChange(PaymentRetryState(
        isRetrying: true,
        attemptNumber: attempt,
        message: 'Retrying payment...',
      ));

      await Future.delayed(retryDelay);
    }
  }

  if (!paymentSuccess) {
    onStateChange(PaymentRetryState(
      isRetrying: false,
      attemptNumber: attempt,
      errorMessage: 'We couldn\'t complete your payment after several attempts. Please try again or use another payment method.',
    ));
  }

  return paymentSuccess;
}

Future<bool> makePaymentAndBookServices({
  required BuildContext context,
  required int orderId,
  required Function navigate,
  required List<ServiceBooking> bookings,
}) async {
  Future<bool> executeBooking() async {
    return await sendServiceBookings(
      navigate: () {},
      paymentMethodId: "",
      bookings: bookings,
      termsAndConditions: [{}],
      orderId: orderId,
    );
  }

  bool bookingSuccess = false;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Processing booking...',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  try {
    bookingSuccess = await executeBooking();
    print("🔍 executeBooking returned: $bookingSuccess");

    // Close loading dialog first
    if (context.mounted) {
      Navigator.of(context).pop(); // Close loading
      await Future.delayed(Duration.zero); // Allow frame to complete
    }

    if (bookingSuccess) {
      toastWidget(message: "Order booked successfully!", isError: false);
      navigate();
      return true;
    }
    return false;
  } on DioException catch (e) {
    print("🔍 DioException caught: $e");
    if (context.mounted) {
      Navigator.of(context).pop(); // Close loading
      await Future.delayed(Duration.zero);
    }
    String errorMsg = "Booking failed. Please try again.";
    if (e.response?.data != null && e.response?.data is Map) {
      errorMsg = e.response?.data['error'] ?? e.response?.data['message'] ?? errorMsg;
    }
    toastWidget(message: errorMsg, isError: true);
    return false;
  } catch (e) {
    print("🔍 Exception caught: $e");
    if (context.mounted) {
      Navigator.of(context).pop(); // Close loading
      await Future.delayed(Duration.zero);
    }
    toastWidget(message: "Error: $e", isError: true);
    return false;
  }
}

Future<bool> makePaymentAndBookServicesafterbooking({
  required BuildContext context,
  required int orderId,
  required int serviceID,
  required Function navigate,
  required Function(bool) onLoadingStateChanged,
}) async {
  bool paymentCancelled = false;

  Future<bool> executePayment() async {
    try {
      String? customerId = await getOrCreateCustomer(
        email: "jaafar5.ahmed@example.com",
        name: "Jaafar5 Ahmed",
        phone: "+1234867890",
      );
      if (customerId == null) {
        return false;
      }

      String? paymentMethodId = await createPaymentMethod();
      if (paymentMethodId == null) {
        return false;
      }

      final paySuccess = await Paybooking(
        navigate: navigate,
        paymentMethodId: paymentMethodId,
        orderId: orderId,
        serviceID: serviceID,
      );

      return paySuccess;
    } catch (e) {
      printServerError("executePayment", e);
      return false;
    }
  }

  onLoadingStateChanged(true);

  final paymentSuccess = await processPaymentWithRetry(
    paymentFunction: executePayment,
    maxRetries: kMaxPaymentRetries,
    retryDelay: kRetryDelay,
    isCancelled: () => paymentCancelled,
    onStateChange: (state) {
      if (state.isPaymentSuccess) {
        toastWidget(message: state.message ?? "Payment successful!", isError: false);
      } else if (state.errorMessage != null) {
        toastWidget(message: state.errorMessage!, isError: true);
      }
    },
  );

  onLoadingStateChanged(false);

  if (paymentSuccess) {
    navigate();
    return true;
  }
  return false;
}

Future<bool> sendServiceBookings({
  required Function navigate,
  required String paymentMethodId,
  required List<ServiceBooking> bookings,
  required List<Map<String, dynamic>> termsAndConditions,
  required int orderId,
}) async {
  print("══════════════════════════════════════════════");
  print("🚀 sendServiceBookings START");
  print("📦 Bookings count: ${bookings.length}");
  for (int i = 0; i < bookings.length; i++) {
    print("   [$i] id=${bookings[i].serviceId} type=${bookings[i].serviceType}");
  }
  print("══════════════════════════════════════════════");

  if (bookings.isEmpty) return false;

  final Dio dio = Dio();

  /// ✅ FINAL services list (DO NOT collapse by category)
  final List<Map<String, dynamic>> services = [];

  /// ✅ SHARED travel proof (Airport + Ride)

  // ───────────────────── HELPERS ─────────────────────

  void debugPrintMap(Map<String, dynamic> map, {String prefix = ""}) {
    map.forEach((key, value) {
      if (value is List) {
        print("$prefix$key → List(${value.length})");
        for (int i = 0; i < value.length; i++) {
          print("$prefix  [$i] → ${value[i]}");
        }
      } else if (value is MultipartFile) {
        print("$prefix$key → MultipartFile(${value.filename})");
      } else {
        print("$prefix$key → $value");
      }
    });
  }

  Future<List<MultipartFile>> buildFiles(List<String> paths) async {
    final List<MultipartFile> files = [];
    
    for (final p in paths) {
      final file = File(p);
      if (await file.exists()) {
        final filename = p.split('/').last.split('\\').last;
        files.add(await MultipartFile.fromFile(p, filename: filename));
        print("📁 Added file: $filename from path: $p");
      } else {
        print("⚠️ File not found and skipped: $p");
      }
    }
    
    if (files.isEmpty && paths.isNotEmpty) {
      throw Exception("No valid files found. ${paths.length} file(s) referenced but none exist.");
    }
    
    return files;
  }

  // ───────────────────── BOOKINGS LOOP ─────────────────────

  for (int i = 0; i < bookings.length; i++) {
    final b = bookings[i];

    print("──────────────────────────────────────────────");
    print("🔁 Booking #$i | ServiceType: ${b.serviceType}");
    print("   date: ${b.date}");
    print("   time: ${b.time}");
    print("   pickup: ${b.pickup}");
    print("   images: ${b.images}");

    final Map<String, dynamic> serviceData = {
      "id": b.serviceId,
      "category_id": _mapCategoryId(b.serviceType),
    };

    // -------------------- DATES --------------------
    if (b.date != null) {
      serviceData["date"] = b.date!.toIso8601String().split("T").first;
    }
    if (b.date != null) {
      serviceData["start_date"] = b.date!.toIso8601String().split("T").first;
    }

    if (b.startDate != null) {
      serviceData["start_date"] =
          b.startDate!.toIso8601String().split("T").first;
      serviceData["date"] = b.startDate!.toIso8601String().split("T").first;serviceData["end_date"] =
          b.startDate!.toIso8601String().split("T").first;
    }

    if (b.checkInDate != null) {
      serviceData["start_date"] =
          b.checkInDate!.toIso8601String().split("T").first;
      serviceData["check_in_date"] =
          b.checkInDate!.toIso8601String().split("T").first;
      serviceData["date"] = b.checkInDate!.toIso8601String().split("T").first;serviceData["end_date"] =
          b.startDate!.toIso8601String().split("T").first;
    }

    if (b.checkOutDate != null) {
      serviceData["check_out_date"] =
          b.checkOutDate!.toIso8601String().split("T").first;
      serviceData["end_date"] =
          b.checkOutDate!.toIso8601String().split("T").first;
    } else if (b.date != null) {
      // Default end_date for services without check_out_date (like Airport, Ride)
      serviceData["end_date"] = b.date!.toIso8601String().split("T").first;
    }

    // -------------------- TIME --------------------
    print("   Checking time - b.time = ${b.time}, b.arrivalTime = ${b.arrivalTime}");
    if (b.time != null) {
      final timeStr = "${b.time!.hour.toString().padLeft(2, '0')}:${b.time!.minute.toString().padLeft(2, '0')}";
      serviceData["time"] = timeStr;
      serviceData["start_time"] = timeStr;
      print("   ✅ Added time: $timeStr");
    } else if (b.arrivalTime != null) {
      final convertedTime = convertTo24Hour(b.arrivalTime!);
      serviceData["arrival_time"] = b.arrivalTime;
      serviceData["time"] = convertedTime;
      serviceData["start_time"] = convertedTime;
      print("   ✅ Added arrival_time: ${b.arrivalTime} -> $convertedTime");
    } else {
      // Default time for services without time field (like Paper Service)
      serviceData["time"] = "12:00";
      serviceData["start_time"] = "12:00";
      print("   ⚠️ No time set, using default: 12:00");
    }
    
    // Default end_time if not set
    if (!serviceData.containsKey("end_time")) {
      serviceData["end_time"] = serviceData["start_time"] ?? "14:00";
    }

    // -------------------- LOCATION --------------------
    if (b.pickup != null) {
      serviceData["pickup"] = b.pickup!.toJson();
    }

    if (b.dropoff != null) {
      serviceData["dropoff"] = b.dropoff!.toJson();
    }

    // -------------------- COUNTS --------------------
    if (b.numberOfPassengers != null) {
      serviceData["passengers_count"] = b.numberOfPassengers;
    }

    if (b.numberOfGuests != null) {
      serviceData["guests_count"] = b.numberOfGuests;
    }

    // -------------------- TEXT --------------------
    if (b.notes?.isNotEmpty == true) {
      serviceData["service_description"] = b.notes;
    }

    if (b.selectedAddOns?.isNotEmpty == true) {
      serviceData["selected_addons"] = b.selectedAddOns;
    }

    if (b.selectedPaperServices?.isNotEmpty == true) {
      const List<String> backendServices = [
        "address_of_residence",
        "sim_number",
        "phone_number",
        "bank_account",
        "health_card",
        "id_card",
      ];

      final Map<String, dynamic> servicesMap = {};

      for (final service in backendServices) {
        servicesMap[service] = {
          "selected":
              b.selectedPaperServices?.contains(service) == true ? 1 : 0,
        };
      }
      serviceData["services"] = servicesMap;
    }

    // -------------------- FILES --------------------
    if (b.images?.isNotEmpty == true) {
      final travelProofFiles = await buildFiles(b.images!);
      serviceData["travel_proof"] = travelProofFiles;

      print("🛂 travel_proof attached (${travelProofFiles.length})");
    }

    print("📦 FINAL serviceData:");
    debugPrintMap(serviceData, prefix: "   ");

    services.add(serviceData);
  }

  // ───────────────────── FINAL PAYLOAD ─────────────────────

  final formData = FormData();
  
  void addNestedFields(dynamic value, String prefix) {
    if (value is MultipartFile) {
      formData.files.add(MapEntry(prefix, value));
    } else if (value is Map<String, dynamic>) {
      value.forEach((k, v) {
        addNestedFields(v, "${prefix}[$k]");
      });
    } else if (value is List) {
      if (value.isNotEmpty && value.first is MultipartFile) {
        // For list of MultipartFile, add each file - single file uses key without index
        for (int j = 0; j < value.length; j++) {
          final fileKey = value.length == 1 ? prefix : "${prefix}[$j]";
          formData.files.add(MapEntry(fileKey, value[j]));
        }
      } else {
        // For list of non-files, add each item
        for (int j = 0; j < value.length; j++) {
          final item = value[j];
          if (item != null) {
            addNestedFields(item, "${prefix}[]");
          }
        }
      }
    } else if (value != null) {
      formData.fields.add(MapEntry(prefix, value.toString()));
    }
  }
  
  for (int i = 0; i < services.length; i++) {
    services[i].forEach((key, value) {
      addNestedFields(value, "services[$i][$key]");
    });
  }
  
  for (int i = 0; i < termsAndConditions.length; i++) {
    formData.fields.add(MapEntry("terms_and_conditions[$i]", termsAndConditions[i].toString()));
  }

  print("══════════════════════════════════════════════");
  print("📤 FORMDATA FIELDS");

  for (final f in formData.fields) {
    print("FIELD → ${f.key} = ${f.value}");
  }

  print("──────────────────────────────────────────────");
  print("📁 FORMDATA FILES (${formData.files.length})");
  for (final f in formData.files) {
    print("FILE → ${f.key} = ${f.value.filename} (${f.value.length} bytes)");
  }

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('tokenClient');

  try {
    final response = await dio.post(
      "https://canbridge.devarch-digital.com/api/customer/order/book/$orderId",
      data: formData,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "multipart/form-data",
        },
      ),
    );

    final statusCode = response.statusCode;
    final data = response.data;
    
    print("✅ STATUS: $statusCode");
    print("✅ RESPONSE: $data");

    if (data is Map) {
      final error = data['error'];
      if (error != null) {
        throw Exception(error.toString());
      }
    }

    if (statusCode == 200 || statusCode == 201) {
      return true;
    } else {
      throw Exception("Booking failed with status $statusCode");
    }
  } on DioException catch (e) {
    printServerError("sendServiceBookings", e, response: e.response?.data);
    final errorMsg = e.response?.data is Map 
        ? (e.response?.data['error'] ?? e.response?.data['message'] ?? 'Network error')
        : 'Network error';
    throw Exception(errorMsg);
  } catch (e) {
    printServerError("sendServiceBookings", e);
    rethrow;
  }
}

String convertTo24Hour(String time12h) {
  // Normalize spaces
  var t = time12h.replaceAll(RegExp(r'\s+'), ' ').trim();

  // Try to match hh:mm with optional AM/PM (case-insensitive)
  final regex = RegExp(r'^(\d{1,2}):(\d{2})(?:\s*([AaPp][Mm]))?\$');
  final match = regex.firstMatch(t);

  if (match != null) {
    int hour = int.parse(match.group(1)!);
    int minute = int.parse(match.group(2)!);
    final ampm = match.group(3)?.toUpperCase();

    if (ampm != null) {
      if (ampm == 'PM' && hour != 12) hour += 12;
      if (ampm == 'AM' && hour == 12) hour = 0;
    } else {
      // No AM/PM provided — assume 24-hour if hour in 0..23
      if (hour < 0 || hour > 23) {
        throw FormatException('Invalid hour value: $hour in $time12h');
      }
    }

    final hourStr = hour.toString().padLeft(2, '0');
    final minuteStr = minute.toString().padLeft(2, '0');
    print('Converted: $hourStr:$minuteStr');
    return '$hourStr:$minuteStr';
  }

  // Fallback: try to extract hh:mm anywhere in the string
  final loose = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(t);
  if (loose != null) {
    final h = int.parse(loose.group(1)!);
    final m = int.parse(loose.group(2)!);
    if (h < 0 || h > 23 || m < 0 || m > 59) {
      throw FormatException('Invalid time: $time12h');
    }
    final hourStr = h.toString().padLeft(2, '0');
    final minuteStr = m.toString().padLeft(2, '0');
    print('Converted (loose): $hourStr:$minuteStr');
    return '$hourStr:$minuteStr';
  }

  throw FormatException('Invalid time format: $time12h');
}

Future<bool> Paybooking({
  required Function navigate,
  required String paymentMethodId,
  required int orderId,
  required int serviceID,
}) async {
  Map<String, dynamic> requestBody = {
    "payment_method_id": paymentMethodId,
  };

  print("📤 Sending booking request: $requestBody");
  print("url: /customer/order/$orderId/pay/all");

  final response = await post(
    url: "/customer/order/$orderId/pay/all",
    body: requestBody,
    haveToken: true,
  );
  print("✅ API Response: $response");

  final statusCode = response['_statusCode'];

  if (statusCode == 200 || statusCode == 201) {
    toastWidget(
      message: "Your order has been paid successfully.",
      isError: false,
    );

    navigate();
    return true;
  } else {
    final errorMessage = response['message'] ?? response['error'] ?? response.toString();
    printServerError("Paybooking", errorMessage, response: response);
    toastWidget(
      message: "Booking failed: $errorMessage",
      isError: true,
    );
    return false;
  }
}

int _mapCategoryId(String serviceType) {
  final normalized = serviceType.toLowerCase().trim();
  if (normalized.contains('airport')) return 1;
  if (normalized.contains('rental') && normalized.contains('home')) return 3;
  if (normalized.contains('paper')) return 4;
  if (normalized.contains('ride')) return 5;
  if (normalized.contains('other')) return 6;
  if (normalized.contains('accommodation') || normalized.contains('rental')) return 7;
  return 0;
}

Future<String?> getOrCreateCustomer({
  required String email,
  required String name,
  required String phone,
}) async {
  try {
    print("00");
    var existingCustomerId = await getStoredCustomerId(email);
    if (existingCustomerId != null) return existingCustomerId;
    print("000");
    
    final stripeSecret = await getStripeSecret();
    if (stripeSecret == null) return null;
    
    // Create a new customer
    var response = await http.post(
      Uri.parse('https://api.stripe.com/v1/customers'),
      headers: {
        'Authorization': 'Bearer $stripeSecret',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'email': email,
        'name': name,
        'phone': phone,
      },
    );
    print(response.body);
    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      await storeCustomerId(email, data['id']); // Store for future use
      return data['id'];
    } else {
      printServerError("getOrCreateCustomer", "HTTP ${response.statusCode}", response: json.decode(response.body));
    }
  } catch (e) {
    printServerError("getOrCreateCustomer", e);
  }
  return null;
}

Future<String?> createPaymentMethod() async {
  try {
    CardDetails(
      number: "4242424242424242",
      expirationMonth: 12,
      expirationYear: 2025,
      cvc: "123",
    );
    final paymentMethod = await Stripe.instance.createPaymentMethod(
      params: const PaymentMethodParams.card(
        paymentMethodData: PaymentMethodData(
          billingDetails: BillingDetails(
            name: "Jaafar2 Ahmed",
            email: "jaafar2.ahmed@example.com",
            phone: "+1234767890",
          ),
        ),
      ),
    );

    print("Payment Method ID: ${paymentMethod.id}");
    return paymentMethod.id;
  } catch (e) {
    toastWidget(
      message: "Error creating payment method: $e",
      isError: true,
    );
    print("Error creating payment method: $e");
    return null;
  }
}

Future<bool> attachPaymentMethodToCustomer(
    String customerId, String paymentMethodId) async {
  try {
    final stripeSecret = await getStripeSecret();
    if (stripeSecret == null) return false;
    
    // Fetch payment method details
    var response = await http.get(
      Uri.parse('https://api.stripe.com/v1/payment_methods/$paymentMethodId'),
      headers: {
        'Authorization': 'Bearer $stripeSecret',
      },
    );
    print(response.body);
    if (response.statusCode == 200) {
      var data = json.decode(response.body);

      // Check if the payment method is already attached to a customer
      if (data['customer'] != null) {
        if (data['customer'] == customerId) {
          print("Payment Method is already attached to this customer.");
          return true; // No need to attach again
        } else {
          print("Payment Method is already attached to another customer.");
          return false; // Cannot attach it to a different customer
        }
      }
    }

    // Attach the payment method if not already linked
    var attachResponse = await http.post(
      Uri.parse(
          'https://api.stripe.com/v1/payment_methods/$paymentMethodId/attach'),
      headers: {
        'Authorization': 'Bearer $stripeSecret',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'customer': customerId,
      },
    );

    if (attachResponse.statusCode == 200) {
      print("Payment Method successfully attached to Customer.");
      return true;
    } else {
      printServerError("attachPaymentMethodToCustomer", "HTTP ${attachResponse.statusCode}", response: json.decode(attachResponse.body));
      return false;
    }
  } catch (e) {
    printServerError("attachPaymentMethodToCustomer", e);
    return false;
  }
}

Future<Map<String, dynamic>?> createPaymentIntent(
    String customerId, String paymentMethodId) async {
  try {
    final stripeSecret = await getStripeSecret();
    if (stripeSecret == null) return null;
    
    final body = {
      'amount': '1555',
      'currency': 'usd',
      'customer': customerId,
      'payment_method': paymentMethodId,
      'confirm': 'true',
    };

    final response = await http.post(
      Uri.parse('https://api.stripe.com/v1/payment_intents'),
      headers: {
        'Authorization': 'Bearer $stripeSecret',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: body,
    );

    print("Stripe API Response: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      printServerError("createPaymentIntent", "HTTP ${response.statusCode}", response: json.decode(response.body));
      return null;
    }
  } catch (err) {
    printServerError("createPaymentIntent", err);
    return null;
  }
}

// Function to make the payment
Future<bool> makePayment({required int id}) async {
  try {
    String? customerId = await getOrCreateCustomer(
        email: "jaafar5.ahmed@example.com",
        name: "Jaafar5 Ahmed",
        phone: "+1234867890");
    if (customerId == null) return false;

    String? paymentMethodId = await createPaymentMethod();
    if (paymentMethodId == null) return false;
    final String url =
        "https://canbridge.devarch-digital.com/api/customer/order/$id/pay-remaining";
    String token = 'Bearer ${storage.getString(key: StorageKeys.accessToken)}';

    final response = await http.post(
      Uri.parse(url),
      headers: {
        "Content-Type": "application/json",
        "Authorization": token,
        'Accept': 'application/json',
      },
      body: jsonEncode({"payment_method_id": paymentMethodId}),
    );

    if (response.statusCode == 200) {
      print("Payment successful: ${response.body}");
    } else {
      final errorResponse = json.decode(response.body);
      printServerError("makePayment", "HTTP ${response.statusCode}", response: errorResponse);
    }
    return true;
  } catch (e) {
    printServerError("makePayment", e);
    return false;
  }
}

Future<void> storeCustomerId(String email, String customerId) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString("stripe_customer_$email", customerId);
}

Future<String?> getStoredCustomerId(String email) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString("stripe_customer_$email");
}

Future<Map<String, dynamic>> post({
  required String url,
  required Map<String, dynamic> body,
  required bool haveToken,
}) async {
  print("https://canbridge.devarch-digital.com/api$url");
  final completeUrl = Uri.parse("https://canbridge.devarch-digital.com/api$url");
  final requestHeader = <String, String>{
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  if (haveToken) {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('tokenClient');
    if (token != null && token.isNotEmpty) {
      requestHeader['Authorization'] = 'Bearer $token';
    }
  }

  try {
    final response = await http.post(
      completeUrl,
      headers: requestHeader,
      body: json.encode(body),
    );

    Map<String, dynamic> mapResponse;
    try {
      mapResponse = json.decode(response.body) as Map<String, dynamic>;
    } catch (_) {
      // If the body isn't valid JSON, still return something usable
      mapResponse = {'raw': response.body};
    }

    // Attach status code + convenience flag so callers can read it
    mapResponse['_statusCode'] = response.statusCode;
    mapResponse['_ok'] =
        (response.statusCode == 200 || response.statusCode == 201);

    // Pretty print (optional)
    const encoder = JsonEncoder.withIndent('  ');
    print("📦 Server Response:\n${encoder.convert(mapResponse)}");

    // Always return the map so the caller can decide what to do
    return mapResponse;
  } catch (error) {
    // Network/other error: still return a structured map
    printServerError("post($url)", error);
    final err = {
      '_statusCode': -1,
      '_ok': false,
      'message': 'Failed to post data',
      'error': error.toString(),
    };
    return err;
  }
}

void showPaymentBottomSheet(
  BuildContext context,
  int orderId,
  int serviceID,
  Function navigate,
) {
  bool _isLoading = false;
  int _retryAttempt = 0;
  String? _statusMessage;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    isDismissible: !_isLoading,
    enableDrag: !_isLoading,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (BuildContext ctx) {
      return StatefulBuilder(
        builder: (context, setState) {
          return WillPopScope(
            onWillPop: () async => !_isLoading,
            child: Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Card Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_isLoading)
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            if (_isLoading) return;
                            Navigator.of(context).pop();
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),

              /*    if (_isLoading && _statusMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.blue.shade700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _statusMessage!,
                              style: TextStyle(
                                color: Colors.blue.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],*/

              /*    if (_retryAttempt > 0 && !_isLoading && _statusMessage == null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.orange.shade700,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Previous attempt failed. Tap "Try Again" to retry.',
                              style: TextStyle(
                                color: Colors.orange.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
*/
                  SizedBox(
                    height: 60,
                    child: CardField(
                      onCardChanged: (card) {
                        if (card != null && card.complete) {
                          print("Stripe card details are complete ✅");
                        }
                      },
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Enter your card details',
                      ),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : () async {
                              setState(() {
                                _isLoading = true;
                                _retryAttempt = 0;
                                _statusMessage = 'Processing payment (Attempt 1 of $kMaxPaymentRetries)';
                              });

                              final success = await makePaymentAndBookServicesafterbooking(
                                navigate: navigate,
                                orderId: orderId,
                                context: context,
                                serviceID: serviceID,
                                onLoadingStateChanged: (isLoading) {
                                  setState(() {
                                    _isLoading = isLoading;
                                    if (!isLoading) {
                                      _statusMessage = null;
                                    }
                                  });
                                },
                              );

                              if (!success && context.mounted) {
                                setState(() {
                                  _isLoading = false;
                                  _statusMessage = null;
                                  _retryAttempt++;
                                });
                              } else if (context.mounted) {
                                Navigator.of(context).pop();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _isLoading
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text('Processing...'),
                              ],
                            )
                          : Text(_retryAttempt > 0 ? 'Try Again' : 'Confirm and Pay'),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () async {
                        toastWidget(message: "Simulating payment success...", isError: false);
                        await Future.delayed(const Duration(milliseconds: 500));
                        navigate();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.green,
                        side: const BorderSide(color: Colors.green),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Simulate Payment Success (Debug)'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
