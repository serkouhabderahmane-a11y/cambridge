import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/data/models/login_response_model.dart';
import 'package:canbridge_clean/src/presentation/controllers/auth_controller.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import '../models/booking_step.dart';
import '../models/booking_request.dart';
import '../models/service_booking.dart';
import '../models/forms/forms.dart';
import '../repository/booking_repository.dart';

class SelectedService {
  final String id;
  final String title;
  final double price;
  final ServiceType serviceType;
  final double? pricePerKm;
  final double? pricePerNight;
  final int? nights;
  final Map<String, double>? serviceOptions;
  final double? rideHourlyRate;

  SelectedService({
    required this.id,
    required this.title,
    required this.price,
    required this.serviceType,
    this.pricePerKm,
    this.pricePerNight,
    this.nights,
    this.serviceOptions,
    this.rideHourlyRate,
  });

  double get totalPrice {
    double total = price;
    
    if (pricePerKm != null && pricePerKm! > 0) {
      total += pricePerKm!;
    }
    
    if (pricePerNight != null && nights != null && nights! > 0) {
      total += pricePerNight! * nights!;
    }
    
    if (serviceOptions != null) {
      for (final optionPrice in serviceOptions!.values) {
        total += optionPrice;
      }
    }
    
    if (rideHourlyRate != null && rideHourlyRate! > 0) {
      total += rideHourlyRate!;
    }
    
    return total;
  }
}

class BookingController extends GetxController {
  final BookingRepository _repository;
  final AuthController _authController;

  BookingController({
    BookingRepository? repository,
    required AuthController authController,
  })  : _repository = repository ?? BookingRepository(),
        _authController = authController;

  final Rx<BookingStep> currentStep = BookingStep.initial.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString globalError = ''.obs;

  final RxList<SelectedService> selectedServices = <SelectedService>[].obs;
  final RxDouble totalPrice = 0.0.obs;
  final RxInt currentFormIndex = 0.obs;

  final RxMap<String, AirportPickupFormData> airportForms =
      <String, AirportPickupFormData>{}.obs;
  final RxMap<String, RideFormData> rideForms = <String, RideFormData>{}.obs;
  final RxMap<String, AccommodationFormData> accommodationForms =
      <String, AccommodationFormData>{}.obs;
  final RxMap<String, OtherServicesFormData> otherServiceForms =
      <String, OtherServicesFormData>{}.obs;
  final RxMap<String, PaperServiceFormData> paperServiceForms =
      <String, PaperServiceFormData>{}.obs;

  int? _orderId;
  bool _isSubmitting = false;

  @override
  void onClose() {
    resetBooking();
    super.onClose();
  }

  bool get isLoggedIn => _authController.loginResponseModel.value.user != null;

  String? get currentUserId =>
      _authController.loginResponseModel.value.user?.id?.toString();

  bool get canProceedFromSelection =>
      selectedServices.isNotEmpty && currentStep.value == BookingStep.selectingServices;

  bool get canProceedFromForms {
    if (currentStep.value != BookingStep.fillingForms) return false;
    return _areAllFormsValid();
  }

  bool get canSubmit {
    if (currentStep.value != BookingStep.reviewing) return false;
    return selectedServices.isNotEmpty && !_isSubmitting;
  }

  bool get hasError => errorMessage.value.isNotEmpty;

  bool get isSubmitting => _isSubmitting;

  void _log(String message) {
    debugPrint('[BookingController] $message');
  }

  bool checkAuthentication() {
    if (!isLoggedIn) {
      _log('User not authenticated, redirecting to login');
      globalError.value = 'Please login to continue with booking';
      return false;
    }
    globalError.value = '';
    return true;
  }

  void startBookingFlow() {
    _log('Starting booking flow');
    if (!checkAuthentication()) {
      redirectToLogin();
      return;
    }
    resetBooking();
    currentStep.value = BookingStep.selectingServices;
    _log('Booking flow started, step: ${currentStep.value.displayName}');
  }

  void redirectToLogin() {
    Get.toNamed('/login');
  }

  void selectService(SelectedService service) {
    _log('Selecting service: ${service.title} (${service.id})');
    if (!selectedServices.any((s) => s.id == service.id)) {
      selectedServices.add(service);
      _initializeFormForService(service);
      _calculateTotalPrice();
      _log('Service added. Total services: ${selectedServices.length}');
    }
  }

  void removeService(String serviceId) {
    _log('Removing service: $serviceId');
    selectedServices.removeWhere((s) => s.id == serviceId);
    _removeFormForService(serviceId);
    _calculateTotalPrice();
    _log('Service removed. Total services: ${selectedServices.length}');
  }

  void toggleService(SelectedService service) {
    if (selectedServices.any((s) => s.id == service.id)) {
      removeService(service.id);
    } else {
      selectService(service);
    }
  }

  bool isServiceSelected(String serviceId) {
    return selectedServices.any((s) => s.id == serviceId);
  }

  void _initializeFormForService(SelectedService service) {
    switch (service.serviceType) {
      case ServiceType.airportPickup:
        airportForms[service.id] = AirportPickupFormData();
        break;
      case ServiceType.ride:
        rideForms[service.id] = RideFormData();
        break;
      case ServiceType.accommodation:
        accommodationForms[service.id] = AccommodationFormData();
        break;
      case ServiceType.paperService:
        paperServiceForms[service.id] = PaperServiceFormData();
        break;
      case ServiceType.otherServices:
        otherServiceForms[service.id] = OtherServicesFormData();
        break;
    }
  }

  void _removeFormForService(String serviceId) {
    airportForms.remove(serviceId);
    rideForms.remove(serviceId);
    accommodationForms.remove(serviceId);
    otherServiceForms.remove(serviceId);
    paperServiceForms.remove(serviceId);
  }

  void _calculateTotalPrice() {
    totalPrice.value = selectedServices.fold(0, (sum, s) => sum + s.totalPrice);
  }

  bool _areAllFormsValid() {
    for (final service in selectedServices) {
      switch (service.serviceType) {
        case ServiceType.airportPickup:
          final form = airportForms[service.id];
          if (form == null || !form.isValid) return false;
          break;
        case ServiceType.ride:
          final form = rideForms[service.id];
          if (form == null || !form.isValid) return false;
          break;
        case ServiceType.accommodation:
          final form = accommodationForms[service.id];
          if (form == null || !form.isValid) return false;
          break;
        case ServiceType.paperService:
          final form = paperServiceForms[service.id];
          if (form == null || !form.isValid) return false;
          break;
        case ServiceType.otherServices:
          final form = otherServiceForms[service.id];
          if (form == null || !form.isValid) return false;
          break;
      }
    }
    return true;
  }

  Map<String, Map<String, String>> getAllFormErrors() {
    final errors = <String, Map<String, String>>{};
    for (final service in selectedServices) {
      switch (service.serviceType) {
        case ServiceType.airportPickup:
          final form = airportForms[service.id];
          if (form != null && !form.isValid) {
            errors[service.id] = form.errors;
          }
          break;
        case ServiceType.ride:
          final form = rideForms[service.id];
          if (form != null && !form.isValid) {
            errors[service.id] = form.errors;
          }
          break;
        case ServiceType.accommodation:
          final form = accommodationForms[service.id];
          if (form != null && !form.isValid) {
            errors[service.id] = form.errors;
          }
          break;
        case ServiceType.paperService:
          final form = paperServiceForms[service.id];
          if (form != null && !form.isValid) {
            errors[service.id] = form.errors;
          }
          break;
        case ServiceType.otherServices:
          final form = otherServiceForms[service.id];
          if (form != null && !form.isValid) {
            errors[service.id] = form.errors;
          }
          break;
      }
    }
    return errors;
  }

  Future<bool> goToNextStep() async {
    _log('Attempting to go to next step from: ${currentStep.value.displayName}');

    switch (currentStep.value) {
      case BookingStep.initial:
        if (!checkAuthentication()) return false;
        currentStep.value = BookingStep.selectingServices;
        break;

      case BookingStep.selectingServices:
        if (selectedServices.isEmpty) {
          errorMessage.value = 'Please select at least one service';
          return false;
        }
        errorMessage.value = '';
        currentStep.value = BookingStep.fillingForms;
        currentFormIndex.value = 0;
        break;

      case BookingStep.fillingForms:
        if (!_areAllFormsValid()) {
          errorMessage.value = 'Please fill all required fields correctly';
          return false;
        }
        errorMessage.value = '';
        currentStep.value = BookingStep.reviewing;
        break;

      case BookingStep.reviewing:
        return submitBooking();

      case BookingStep.submitting:
        return false;

      case BookingStep.success:
        return false;

      case BookingStep.error:
        currentStep.value = BookingStep.reviewing;
        break;
    }

    _log('Moved to step: ${currentStep.value.displayName}');
    return true;
  }

  bool goToPreviousStep() {
    _log('Attempting to go to previous step from: ${currentStep.value.displayName}');

    if (!currentStep.value.canGoBack) {
      _log('Cannot go back from current step');
      return false;
    }

    final prevStep = currentStep.value.previousStep;
    if (prevStep != null) {
      currentStep.value = prevStep;
      errorMessage.value = '';
      _log('Moved to step: ${currentStep.value.displayName}');
      return true;
    }

    return false;
  }

  void goToStep(BookingStep step) {
    _log('Jumping to step: ${step.displayName}');
    currentStep.value = step;
  }

  void setOrderId(int orderId) {
    _orderId = orderId;
    _log('Order ID set: $orderId');
  }

  List<ServiceBooking> buildServiceBookings() {
    final bookings = <ServiceBooking>[];

    for (final service in selectedServices) {
      ServiceBooking? booking;

      switch (service.serviceType) {
        case ServiceType.airportPickup:
          final form = airportForms[service.id];
          if (form != null) {
            booking = form.toServiceBooking(service.id, service.price);
          }
          break;
        case ServiceType.ride:
          final form = rideForms[service.id];
          if (form != null) {
            booking = form.toServiceBooking(service.id, service.price);
          }
          break;
        case ServiceType.accommodation:
          final form = accommodationForms[service.id];
          if (form != null) {
            booking = form.toServiceBooking(service.id, service.price);
          }
          break;
        case ServiceType.paperService:
          final form = paperServiceForms[service.id];
          if (form != null) {
            booking = form.toServiceBooking(service.id, service.price);
          }
          break;
        case ServiceType.otherServices:
          final form = otherServiceForms[service.id];
          if (form != null) {
            booking = form.toServiceBooking(service.id, service.price);
          }
          break;
      }

      if (booking != null) {
        bookings.add(booking);
      }
    }

    _log('Built ${bookings.length} service bookings');
    return bookings;
  }

  Future<bool> submitBooking() async {
    if (_isSubmitting) {
      _log('Already submitting, ignoring');
      return false;
    }

    if (_orderId == null) {
      errorMessage.value = 'Order ID is missing';
      return false;
    }

    if (!checkAuthentication()) {
      redirectToLogin();
      return false;
    }

    _isSubmitting = true;
    isLoading.value = true;
    currentStep.value = BookingStep.submitting;
    errorMessage.value = '';

    _log('Submitting booking with ${selectedServices.length} services');

    try {
      final bookings = buildServiceBookings();
      
      if (bookings.isEmpty) {
        errorMessage.value = 'No services to book';
        currentStep.value = BookingStep.reviewing;
        _isSubmitting = false;
        isLoading.value = false;
        return false;
      }

      final response = await _repository.submitBooking(
        orderId: _orderId!,
        services: bookings,
      );

      if (response.success) {
        _log('Booking submitted successfully');
        currentStep.value = BookingStep.success;
        return true;
      } else {
        _log('Booking failed: ${response.message}');
        errorMessage.value = response.message ?? 'Booking failed';
        currentStep.value = BookingStep.error;
        return false;
      }
    } catch (e) {
      _log('Booking error: $e');
      errorMessage.value = 'An error occurred. Please try again.';
      currentStep.value = BookingStep.error;
      return false;
    } finally {
      _isSubmitting = false;
      isLoading.value = false;
    }
  }

  void retryBooking() {
    _log('Retrying booking');
    errorMessage.value = '';
    goToStep(BookingStep.reviewing);
  }

  void resetBooking() {
    _log('Resetting booking state');
    currentStep.value = BookingStep.initial;
    isLoading.value = false;
    errorMessage.value = '';
    globalError.value = '';
    selectedServices.clear();
    totalPrice.value = 0.0;
    currentFormIndex.value = 0;
    airportForms.clear();
    rideForms.clear();
    accommodationForms.clear();
    otherServiceForms.clear();
    paperServiceForms.clear();
    _orderId = null;
    _isSubmitting = false;
  }

  void navigateToSuccess() {
    _log('Navigating to success screen');
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => _buildBottomNavWrapper(initialIndex: 1),
      ),
      (_) => false,
    );
  }

  Widget _buildBottomNavWrapper({int initialIndex = 0}) {
    return const BottomNavWrapper();
  }

  Map<String, dynamic> getBookingSummary() {
    return {
      'user_id': currentUserId,
      'order_id': _orderId,
      'services_count': selectedServices.length,
      'total_price': totalPrice.value,
      'services': selectedServices.map((s) => {
            'id': s.id,
            'title': s.title,
            'price': s.price,
            'type': s.serviceType.displayName,
          }).toList(),
    };
  }
}
