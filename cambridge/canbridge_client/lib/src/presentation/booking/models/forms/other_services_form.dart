import 'package:flutter/material.dart';
import 'base_form_model.dart';
import '../service_booking.dart';

class OtherServicesFormData extends BaseFormModel {
  DateTime? selectedDate;
  TimeOfDay selectedTime;
  String? notes;

  OtherServicesFormData({
    this.selectedDate,
    TimeOfDay? selectedTime,
    this.notes,
  }) : selectedTime = selectedTime ?? const TimeOfDay(hour: 10, minute: 0);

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

    if (notes == null || notes!.trim().isEmpty) {
      _errors['notes'] = 'Please provide some details about the service needed';
    } else if (notes!.trim().length < 10) {
      _errors['notes'] = 'Please provide more details (at least 10 characters)';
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

  String get formattedTime =>
      '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';

  ServiceBooking toServiceBooking(String serviceId, double price) {
    return ServiceBooking(
      serviceId: serviceId,
      serviceType: ServiceType.otherServices,
      date: selectedDate,
      time: selectedTime,
      notes: notes,
      price: price,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'date': selectedDate?.toIso8601String(),
        'time': formattedTime,
        'notes': notes,
      };

  OtherServicesFormData copyWith({
    DateTime? selectedDate,
    TimeOfDay? selectedTime,
    String? notes,
  }) =>
      OtherServicesFormData(
        selectedDate: selectedDate ?? this.selectedDate,
        selectedTime: selectedTime ?? this.selectedTime,
        notes: notes ?? this.notes,
      );
}
