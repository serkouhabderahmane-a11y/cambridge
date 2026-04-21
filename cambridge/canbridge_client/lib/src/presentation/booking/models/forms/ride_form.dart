import 'package:flutter/material.dart';
import 'base_form_model.dart';
import '../service_booking.dart';

class RideFormData extends BaseFormModel {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  LocationData? pickup;
  LocationData? dropoff;
  int? numberOfPassengers;
  List<String> selectedImages;

  RideFormData({
    this.selectedDate,
    this.selectedTime,
    this.pickup,
    this.dropoff,
    this.numberOfPassengers,
    List<String>? selectedImages,
  }) : selectedImages = selectedImages ?? [];

  Map<String, String> _errors = {};

  @override
  Map<String, String> get errors => Map.unmodifiable(_errors);

  @override
  bool get isValid => _validate().isValid;

  FormValidationResult _validate() {
    _errors = {};

    if (selectedDate == null) {
      _errors['date'] = 'Please select a date';
    } else if (selectedDate!.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      _errors['date'] = 'Date cannot be in the past';
    }

    if (pickup == null) {
      _errors['pickup'] = 'Pickup location is required';
    } else if (!pickup!.isValid) {
      _errors['pickup'] = 'Invalid pickup location';
    }

    if (dropoff == null) {
      _errors['dropoff'] = 'Drop-off location is required';
    } else if (!dropoff!.isValid) {
      _errors['dropoff'] = 'Invalid drop-off location';
    }

    if (numberOfPassengers == null || numberOfPassengers! <= 0) {
      _errors['passengers'] = 'Number of passengers must be greater than 0';
    } else if (numberOfPassengers! > 10) {
      _errors['passengers'] = 'Maximum 10 passengers allowed';
    }

    return FormValidationResult(
      isValid: _errors.isEmpty,
      errors: _errors,
    );
  }

  @override
  void clearErrors() {
    _errors = {};
  }

  ServiceBooking toServiceBooking(String serviceId, double price) {
    return ServiceBooking(
      serviceId: serviceId,
      serviceType: ServiceType.ride,
      date: selectedDate,
      time: selectedTime,
      pickup: pickup,
      dropoff: dropoff,
      numberOfPassengers: numberOfPassengers,
      images: selectedImages.isNotEmpty ? selectedImages : null,
      price: price,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'date': selectedDate?.toIso8601String(),
        'time': selectedTime != null
            ? '${selectedTime!.hour}:${selectedTime!.minute}'
            : null,
        'pickup': pickup?.toJson(),
        'dropoff': dropoff?.toJson(),
        'passengers': numberOfPassengers,
        'images': selectedImages,
      };

  RideFormData copyWith({
    DateTime? selectedDate,
    TimeOfDay? selectedTime,
    LocationData? pickup,
    LocationData? dropoff,
    int? numberOfPassengers,
    List<String>? selectedImages,
  }) =>
      RideFormData(
        selectedDate: selectedDate ?? this.selectedDate,
        selectedTime: selectedTime ?? this.selectedTime,
        pickup: pickup ?? this.pickup,
        dropoff: dropoff ?? this.dropoff,
        numberOfPassengers: numberOfPassengers ?? this.numberOfPassengers,
        selectedImages: selectedImages ?? this.selectedImages,
      );
}
