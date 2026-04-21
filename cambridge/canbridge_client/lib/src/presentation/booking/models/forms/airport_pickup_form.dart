import 'package:flutter/material.dart';
import 'base_form_model.dart';
import '../service_booking.dart';

class AirportPickupFormData extends BaseFormModel {
  DateTime? selectedDate;
  TimeOfDay selectedTime;
  LocationData? pickup;
  LocationData? dropoff;
  int? numberOfPassengers;
  List<String> selectedImages;
  List<String> availableAddOns;
  List<int> selectedAddOnIndexes;

  AirportPickupFormData({
    this.selectedDate,
    TimeOfDay? selectedTime,
    this.pickup,
    this.dropoff,
    this.numberOfPassengers,
    List<String>? selectedImages,
    List<String>? availableAddOns,
    List<int>? selectedAddOnIndexes,
  })  : selectedTime = selectedTime ?? const TimeOfDay(hour: 12, minute: 0),
        selectedImages = selectedImages ?? [],
        availableAddOns = availableAddOns ?? ['Water bottles', 'Snacks'],
        selectedAddOnIndexes = selectedAddOnIndexes ?? [0, 1];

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
    } else if (numberOfPassengers! > 20) {
      _errors['passengers'] = 'Maximum 20 passengers allowed';
    }

    if (selectedImages.isEmpty) {
      _errors['images'] = 'Please add at least one travel proof image';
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

  List<String> get selectedAddOns =>
      selectedAddOnIndexes.map((i) => availableAddOns[i]).toList();

  ServiceBooking toServiceBooking(String serviceId, double price) {
    return ServiceBooking(
      serviceId: serviceId,
      serviceType: ServiceType.airportPickup,
      date: selectedDate,
      time: selectedTime,
      pickup: pickup,
      dropoff: dropoff,
      numberOfPassengers: numberOfPassengers,
      images: selectedImages,
      selectedAddOns: selectedAddOns,
      price: price,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'date': selectedDate?.toIso8601String(),
        'time': '${selectedTime.hour}:${selectedTime.minute}',
        'pickup': pickup?.toJson(),
        'dropoff': dropoff?.toJson(),
        'passengers': numberOfPassengers,
        'images': selectedImages,
        'addons': selectedAddOns,
      };

  AirportPickupFormData copyWith({
    DateTime? selectedDate,
    TimeOfDay? selectedTime,
    LocationData? pickup,
    LocationData? dropoff,
    int? numberOfPassengers,
    List<String>? selectedImages,
    List<String>? availableAddOns,
    List<int>? selectedAddOnIndexes,
  }) =>
      AirportPickupFormData(
        selectedDate: selectedDate ?? this.selectedDate,
        selectedTime: selectedTime ?? this.selectedTime,
        pickup: pickup ?? this.pickup,
        dropoff: dropoff ?? this.dropoff,
        numberOfPassengers: numberOfPassengers ?? this.numberOfPassengers,
        selectedImages: selectedImages ?? this.selectedImages,
        availableAddOns: availableAddOns ?? this.availableAddOns,
        selectedAddOnIndexes: selectedAddOnIndexes ?? this.selectedAddOnIndexes,
      );
}
