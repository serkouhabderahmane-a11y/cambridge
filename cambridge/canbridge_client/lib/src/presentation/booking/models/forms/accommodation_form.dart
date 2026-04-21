import 'package:flutter/material.dart';
import 'base_form_model.dart';
import '../service_booking.dart';

class AccommodationFormData extends BaseFormModel {
  DateTime? checkInDate;
  DateTime? checkOutDate;
  TimeOfDay selectedTime;
  int? numberOfGuests;
  String? specialRequests;

  AccommodationFormData({
    this.checkInDate,
    this.checkOutDate,
    TimeOfDay? selectedTime,
    this.numberOfGuests,
    this.specialRequests,
  }) : selectedTime = selectedTime ?? const TimeOfDay(hour: 14, minute: 0);

  Map<String, String> _errors = {};

  @override
  Map<String, String> get errors => Map.unmodifiable(_errors);

  @override
  bool get isValid => _validate().isValid;

  FormValidationResult _validate() {
    _errors = {};

    if (checkInDate == null) {
      _errors['checkInDate'] = 'Please select a check-in date';
    } else if (checkInDate!.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      _errors['checkInDate'] = 'Check-in date cannot be in the past';
    }

    if (checkOutDate == null) {
      _errors['checkOutDate'] = 'Please select a check-out date';
    } else if (checkInDate != null && checkOutDate!.isBefore(checkInDate!)) {
      _errors['checkOutDate'] = 'Check-out must be after check-in';
    }

    if (numberOfGuests == null || numberOfGuests! <= 0) {
      _errors['guests'] = 'Number of guests must be greater than 0';
    } else if (numberOfGuests! > 10) {
      _errors['guests'] = 'Maximum 10 guests allowed';
    }

    final minStayDays = 1;
    if (checkInDate != null && checkOutDate != null) {
      final days = checkOutDate!.difference(checkInDate!).inDays;
      if (days < minStayDays) {
        _errors['checkOutDate'] = 'Minimum stay is $minStayDays day';
      }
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

  int get numberOfNights {
    if (checkInDate == null || checkOutDate == null) return 0;
    return checkOutDate!.difference(checkInDate!).inDays;
  }

  String get formattedArrivalTime =>
      '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';

  ServiceBooking toServiceBooking(String serviceId, double price) {
    return ServiceBooking(
      serviceId: serviceId,
      serviceType: ServiceType.accommodation,
      checkInDate: checkInDate,
      checkOutDate: checkOutDate,
      arrivalTime: formattedArrivalTime,
      numberOfGuests: numberOfGuests,
      notes: specialRequests,
      price: price,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'check_in_date': checkInDate?.toIso8601String(),
        'check_out_date': checkOutDate?.toIso8601String(),
        'arrival_time': formattedArrivalTime,
        'guests': numberOfGuests,
        'special_requests': specialRequests,
      };

  AccommodationFormData copyWith({
    DateTime? checkInDate,
    DateTime? checkOutDate,
    TimeOfDay? selectedTime,
    int? numberOfGuests,
    String? specialRequests,
  }) =>
      AccommodationFormData(
        checkInDate: checkInDate ?? this.checkInDate,
        checkOutDate: checkOutDate ?? this.checkOutDate,
        selectedTime: selectedTime ?? this.selectedTime,
        numberOfGuests: numberOfGuests ?? this.numberOfGuests,
        specialRequests: specialRequests ?? this.specialRequests,
      );
}
